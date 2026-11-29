// avp-server runs a two-sided PokéArena battle without Docker: one slot is a
// human in the browser, the other is an agent driving it over HTTP.
//
// It reuses the real engine, dataset and fog-of-war view; only the transport
// is replaced (plain HTTP polling instead of the gateway's WebSocket).
package main

import (
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"net/http"
	"sync"
	"time"

	"github.com/shaumik/PokeArena/internal/ai"
	"github.com/shaumik/PokeArena/internal/domain"
	"github.com/shaumik/PokeArena/internal/engine"
)

const (
	dataDir = "/root/projects/games/pokearena/data"
	version = "gen1-v1"
	listen  = "127.0.0.1:8099"
)

type arena struct {
	mu      sync.Mutex
	dex     *domain.Dex
	pool    *ai.TeamPool
	seed    uint64
	s       *engine.BattleState
	pending [2]*engine.Action
	logs    []engine.LogLine
	winner  *int
	note    string
}

func newArena(dex *domain.Dex, pool *ai.TeamPool, seed uint64) (*arena, error) {
	rng := rand.New(rand.NewSource(int64(seed)))
	human, err := pool.Pick(rng)
	if err != nil {
		return nil, err
	}
	agent, err := pool.Pick(rng)
	if err != nil {
		return nil, err
	}
	s, err := engine.NewBattleFromPicks(dex, fmt.Sprintf("avp-%d", seed), "Kamu", human, "Agent", agent, seed)
	if err != nil {
		return nil, err
	}
	return &arena{dex: dex, pool: pool, seed: seed, s: s}, nil
}

// maybeResolve advances the battle as far as the submitted actions allow.
// Called with mu held.
func (a *arena) maybeResolve() {
	for a.s != nil && !a.s.Ended() {
		switch a.s.Phase {
		case engine.PhaseChoosing:
			if a.pending[0] == nil || a.pending[1] == nil {
				return
			}
			acts := [2]engine.Action{*a.pending[0], *a.pending[1]}
			a.pending = [2]*engine.Action{nil, nil}
			a.logs = append(a.logs, engine.ResolveTurn(a.dex, a.s, acts)...)
		case engine.PhaseReplace:
			var sw [2]*engine.Action
			for side := 0; side < 2; side++ {
				if a.s.Replace[side] {
					if a.pending[side] == nil {
						return
					}
					sw[side] = a.pending[side]
				}
				a.pending[side] = nil
			}
			a.logs = append(a.logs, engine.ResolveReplace(a.s, sw)...)
		default:
			a.note = fmt.Sprintf("unexpected phase %q", a.s.Phase)
			return
		}
	}
	if a.s != nil && a.s.Ended() {
		w := a.s.Winner
		a.winner = &w
	}
}

func legal(a engine.Action, list []engine.Action) bool {
	for _, l := range list {
		if a.Equal(l) {
			return true
		}
	}
	return false
}

func sideOf(r *http.Request) (int, error) {
	switch r.URL.Query().Get("side") {
	case "", "human", "p1", "0":
		return 0, nil
	case "agent", "p2", "1":
		return 1, nil
	}
	return -1, fmt.Errorf("side must be human(0) or agent(1)")
}

func (a *arena) state(w http.ResponseWriter, r *http.Request) {
	side, err := sideOf(r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	resp := map[string]any{
		"ended":   a.s == nil || a.s.Ended(),
		"logs":    a.logs,
		"pending": a.pending[side] != nil,
		"note":    a.note,
	}
	if a.winner != nil {
		resp["winner"] = *a.winner
	}
	if a.s != nil {
		resp["view"] = ai.MakeViewDex(a.dex, a.s, side)
		resp["turn"] = a.s.Turn
		resp["you_waiting"] = a.pending[side] != nil
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(resp)
}

func (a *arena) action(w http.ResponseWriter, r *http.Request) {
	side, err := sideOf(r)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	var in struct {
		Kind         string `json:"kind"`
		Index        int    `json:"index"`
		SwitchTarget *int   `json:"switch_target,omitempty"`
	}
	if err := json.NewDecoder(r.Body).Decode(&in); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	act := engine.Action{Kind: engine.ActionKind(in.Kind), Index: in.Index, SwitchTarget: in.SwitchTarget}

	a.mu.Lock()
	defer a.mu.Unlock()
	if a.s == nil || a.s.Ended() {
		http.Error(w, "battle is over", http.StatusConflict)
		return
	}
	if a.pending[side] != nil {
		http.Error(w, "action already submitted; waiting for opponent", http.StatusConflict)
		return
	}
	list := engine.LegalActionsDex(a.dex, a.s, side)
	if !legal(act, list) {
		legalJSON, _ := json.Marshal(list)
		http.Error(w, fmt.Sprintf("illegal action; legal: %s", legalJSON), http.StatusBadRequest)
		return
	}
	a.pending[side] = &act
	a.maybeResolve()
	w.Header().Set("Content-Type", "application/json")
	_, _ = w.Write([]byte(`{"ok":true}`))
}

func (a *arena) reset(w http.ResponseWriter, r *http.Request) {
	a.mu.Lock()
	defer a.mu.Unlock()
	seed := uint64(time.Now().UnixNano())
	fresh, err := newArena(a.dex, a.pool, seed)
	if err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
		return
	}
	a.seed, a.s, a.pending, a.logs, a.winner, a.note = fresh.seed, fresh.s, [2]*engine.Action{}, nil, nil, ""
	_, _ = w.Write([]byte(`{"ok":true}`))
}

func main() {
	dex, err := domain.LoadDex(dataDir, version)
	if err != nil {
		log.Fatalf("load dex: %v", err)
	}
	pool, err := ai.LoadTeamPool(dex, dataDir+"/ai-teams.json")
	if err != nil {
		log.Fatalf("load teams: %v", err)
	}
	a, err := newArena(dex, pool, uint64(time.Now().UnixNano()))
	if err != nil {
		log.Fatalf("start battle: %v", err)
	}

	mux := http.NewServeMux()
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/" {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		_, _ = w.Write([]byte(page))
	})
	mux.HandleFunc("/api/state", a.state)
	mux.HandleFunc("/api/action", a.action)
	mux.HandleFunc("/api/reset", a.reset)

	log.Printf("AvP server listening on http://%s (seed %d)", listen, a.seed)
	log.Fatal(http.ListenAndServe(listen, mux))
}

const page = `<!doctype html>
<html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AvP — Kamu vs Agent</title>
<style>
:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#0e1016;color:#e8eaf0;font:15px/1.45 system-ui,sans-serif;padding:16px;max-width:760px;margin:auto}
h1{font-size:20px;margin:0 0 4px}header{display:flex;justify-content:space-between;align-items:center;gap:10px;margin-bottom:12px}
small{color:#9aa3b2}.pill{padding:3px 9px;border-radius:99px;background:#1d2230;border:1px solid #2c3446;font-size:12px}
.card{background:#161b26;border:1px solid #273044;border-radius:14px;padding:14px;margin-bottom:12px}
.row{display:flex;justify-content:space-between;gap:10px;align-items:center;flex-wrap:wrap}
.name{font-weight:700;font-size:17px}.type{font-size:11px;padding:2px 7px;border-radius:6px;background:#2c3446;margin-right:4px;text-transform:capitalize}
.bar{height:9px;border-radius:99px;background:#222a3a;overflow:hidden;margin:7px 0}.bar>i{display:block;height:100%;background:linear-gradient(90deg,#37d67a,#9be15d);transition:width .3s}.bar.low>i{background:linear-gradient(90deg,#ff5d5d,#ffb347)}
.hp{font-variant-numeric:tabular-nums;font-size:13px;color:#b9c2d0}
button{border:1px solid #35405a;background:#222a3a;color:#e8eaf0;border-radius:10px;padding:9px 11px;margin:4px 4px 0 0;cursor:pointer;font-size:14px}
button:hover{background:#2d3850}button:disabled{opacity:.45;cursor:default}button.go{background:#2f6df6;border-color:#2f6df6}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:8px}.moves{display:flex;flex-wrap:wrap;gap:6px;margin-top:10px}
.move{min-width:130px;text-align:left}.move b{display:block}.move span{font-size:11px;color:#9aa3b2}
#log{height:190px;overflow:auto;font-size:13px;background:#0c1018;border-radius:10px;padding:10px;border:1px solid #222a3a}
#log div{padding:2px 0;border-bottom:1px solid #171d29;color:#c3cad8}#log div.s0{color:#8ecbff}#log div.s1{color:#ffb0a0}
#msg{color:#ffd479;min-height:20px;margin-top:6px;font-size:13px}
</style></head><body>
<header><div><h1>AvP ⚔️</h1><small>Kamu vs Agent · PokéArena engine</small></div><span class="pill" id="turn">Turn —</span></header>
<div id="msg"></div>
<div class="card"><div class="row"><div><span class="name" id="foeName">—</span> <span id="foeTypes"></span></div><small>LAWAN</small></div><div class="bar" id="foeBar"><i style="width:0"></i></div><div class="hp" id="foeHp"></div></div>
<div class="card"><div class="row"><div><span class="name" id="myName">—</span> <span id="myTypes"></span></div><small>KAMU</small></div><div class="bar" id="myBar"><i style="width:0"></i></div><div class="hp" id="myHp"></div><div class="moves" id="actions"></div></div>
<div class="card"><div class="row"><b>Log pertarungan</b><button onclick="reset()">Battle baru</button></div><div id="log"></div></div>
<script>
const $=id=>document.getElementById(id);let lastKey="";
function typesHTML(p){return (p.type2?[p.type1,p.type2]:[p.type1]).map(t=>'<span class="type">'+t+'</span>').join('')}
function bar(el,pct){const e=$(el);e.className='bar'+(pct<=25?' low':'');e.firstElementChild.style.width=pct+'%'}
async function poll(){try{
 const d=await (await fetch('/api/state?side=human')).json();const v=d.view;
 $('turn').textContent='Turn '+(v? v.turn:0);$('msg').textContent=d.note||'';
 if(!v){return}
 $('foeName').textContent=v.foe.name;$('foeTypes').innerHTML=typesHTML(v.foe);bar('foeBar',v.foe.hp_pct||0);$('foeHp').textContent=(v.foe.hp_pct||0)+'% HP';
 const me=v.self.team[v.self.active];$('myName').textContent=me.name;$('myTypes').innerHTML=typesHTML(me);bar('myBar',Math.round(100*me.hp/me.max_hp));$('myHp').textContent=me.hp+' / '+me.max_hp+' HP';
 const key=JSON.stringify([v.turn,v.phase,v.replace,v.self.active,d.pending]);
 const box=$('actions');
 if(key!==lastKey){lastKey=key;box.innerHTML='';
  if(d.ended){$('msg').textContent=d.winner===0?'Kamu menang! 🎉':d.winner===1?'Agent menang. Coba lagi!':'Seri!';return}
  if(d.pending){box.innerHTML='<small>Menunggu langkah Agent…</small>';return}
  for(const a of v.legal_actions||[]){
   const b=document.createElement('button');
   if(a.kind==='switch'){const p=v.self.team[a.index];b.textContent='Ganti → '+p.name;b.className='go';}
   else{const m=me.moves[a.index];const nm=(m?(m.move_id||m.name):'Struggle')||'Struggle';b.className='move';b.innerHTML='<b>'+nm.replace(/-/g,' ')+'</b><span>'+(m?m.type:'normal')+' · '+(m&&m.bp?m.bp+' BP':'status')+' · PP '+(m?m.pp:'—')+'</span>';}
   b.onclick=()=>send(a);box.appendChild(b);
  }
 }
 $('log').innerHTML=(d.logs||[]).slice(-60).map(l=>'<div class="s'+l.side+'">'+l.text+'</div>').join('');
 }catch(e){$('msg').textContent='Koneksi putus: '+e.message}}
async function send(a){$('msg').textContent='Mengirim…';const r=await fetch('/api/action?side=human',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(a)});if(!r.ok)$('msg').textContent=await r.text();lastKey='';poll()}
async function reset(){await fetch('/api/reset',{method:'POST'});lastKey='';poll()}
poll();setInterval(poll,800);
</script></body></html>`
