<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="description" content="Watch six Pong policies play the same ball. Compare learning from replay, simulated practice and planning.">
<title>Pong · World Model Lab</title>
<style>
:root{--ink:#132e2c;--dim:#475e5c;--blue:#244bba;--paper:#faf9f4;--line:#ced8d1;--green:#c5ef84;--night:#10322f}
*{box-sizing:border-box}
body{margin:0;background:var(--paper);color:var(--ink);font:1rem/1.55 system-ui,sans-serif}
main{width:min(1060px,91%);margin:auto}
a{color:var(--blue);text-underline-offset:4px}
header,footer,nav,.row,.controls,.tools,.legend{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px}
header{border-bottom:1px solid var(--line);padding:22px 0}
.brand{display:flex;align-items:center;gap:10px;font-weight:730;letter-spacing:-.035em;font-size:1.1rem}
nav{font-size:.92rem;gap:23px}nav a{text-decoration:none;color:inherit}nav a:hover{text-decoration:underline}
section{padding:44px 0;border-bottom:1px solid var(--line)}#methods{padding-top:43px}
h1,h2,h3,p{margin:0}h1,h2{font-family:Georgia,serif;font-weight:400;letter-spacing:-.05em;line-height:1.05}
h1{font-size:clamp(2.75rem,6vw,5rem);margin:14px 0 24px}h1 em{color:var(--blue)}
h2{font-size:clamp(2.1rem,4.25vw,3.3rem);margin:9px 0 18px}
h3{font-size:1.15rem;letter-spacing:-.025em;line-height:1.35}
p{color:var(--dim);max-width:760px}strong{color:var(--ink)}
small,.label{font:600 .8rem/1.45 ui-monospace,monospace;letter-spacing:.065em;text-transform:uppercase}.label{color:var(--blue)}
#methods .lead{font-size:1.12rem;max-width:815px}
.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));column-gap:42px;row-gap:20px;margin-top:25px}
.method{border-top:2px solid var(--c);padding-top:15px;display:grid;grid-template-columns:52px 1fr;align-items:start;gap:14px}
.method svg{color:var(--c);background:#eeefe9;border-radius:12px;width:52px;height:52px}
.method p,.grid p{margin-top:6px}
small{color:var(--dim)}.small{color:var(--dim);font-size:.91rem;line-height:1.55}
summary{cursor:pointer;font-weight:620;padding:14px 0}
details{margin-top:18px;border-top:1px solid var(--line)}
details p{margin:0 0 12px}
button,select{font:inherit;font-size:.92rem;font-weight:580;cursor:pointer;background:#fffefa;border:1px solid #afbeb6;color:inherit;border-radius:8px;padding:8px 13px;max-width:100%}
button:hover,select:hover{border-color:currentColor}
button[aria-pressed=true]{background:var(--blue);color:#fff;border-color:var(--blue)}
button:focus-visible,summary:focus-visible,a:focus-visible,input:focus-visible,select:focus-visible{outline:3px solid #eb8a35;outline-offset:3px}
.facts{display:grid;grid-template-columns:repeat(3,1fr);gap:26px;margin:22px 0}
.facts article{border-left:2px solid #bbcabe;padding-left:17px}
.facts p{margin-top:6px}.facts b{font-size:1.2rem;letter-spacing:-.03em}
#variants .grid{margin-top:0}
#paperInfo{margin-top:15px;display:grid;grid-template-columns:1fr 1fr;gap:14px 30px}
#paperInfo p{margin:3px 0}.tools{justify-content:flex-start;gap:9px;margin:14px 0}
.showcase{background:var(--night);color:#f7fbf6;padding:clamp(14px,2.4vw,28px);border-radius:16px;margin-top:24px}
.showcase small,.showcase p{color:#c5dad3}
.showcase .tools{margin:0}.showcase .tools label{font-size:.9rem}
.showcase select{color:#fff;background:#204640;border:1px solid #74938b;padding:6px 9px}
.showcase button{border:1px solid #779c93;background:transparent;color:white}
.showcase button[aria-pressed=true],#play{background:var(--green);border-color:var(--green);color:#183932}
.courts{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:19px 23px;margin:22px 0}
.court{min-width:0;border-top:1px solid #49706a;padding-top:13px}
.court .row{gap:5px}.court b{font-size:1rem}.court svg{display:block;width:100%;max-height:164px;margin:7px auto}
.court output{font-size:.88rem;font-weight:600;color:#d0dfda}
.caption{display:flex;justify-content:space-between;gap:6px;color:#cee1da;font-size:.9rem;font-variant-numeric:tabular-nums}
.controls{border-top:1px solid #49706a;padding-top:18px}.controls input{flex:1;min-width:76px;accent-color:var(--green);cursor:pointer}.controls output{font-variant-numeric:tabular-nums}
#play{min-width:88px}.showcase .legend{font-size:.9rem;justify-content:flex-start;color:#d5e3df;margin-top:13px}
.showcase .legend b{color:var(--green)}.showcase .tools button{font-size:.88rem;padding:7px 10px}
.chartgrid{display:grid;grid-template-columns:1fr 1fr;gap:34px;margin-top:22px}
figure{margin:0;min-width:0}.bars{display:grid;gap:13px;margin-top:16px}
.barRow{display:grid;grid-template-columns:minmax(108px,auto) 1fr 61px;gap:10px;align-items:center;font-size:.91rem}
.barRow strong{text-align:right;font-variant-numeric:tabular-nums}.bar{height:12px;background:#e3e8e1;border-radius:3px;overflow:hidden}.bar i{display:block;height:100%;background:var(--c)}
#curve{display:block;width:100%;margin:20px 0 5px;max-height:325px}.legend{justify-content:flex-start;gap:8px 19px}
#keys button{background:transparent;font-size:.9rem;border-color:transparent;color:var(--ink);padding:4px 0;display:inline-flex;align-items:center;gap:7px}
#keys button:before{content:'';background:var(--c);height:4px;width:19px}#keys button[aria-pressed=false]{text-decoration:line-through;color:#6d7772}
#keys button[aria-pressed=false]:before{background:#bfccc4}
#budgetText{margin-top:14px}.result{margin-top:24px;padding:18px 22px;background:#e9eee5;border-radius:10px}.result p{max-width:none}
table{border-collapse:collapse;width:100%;text-align:right;font-variant-numeric:tabular-nums;font-size:.92rem}
td,th{padding:10px 5px;border-bottom:1px solid var(--line)}td:first-child,th:first-child{text-align:left}
.scroll{overflow-x:auto}footer{font-size:.94rem;padding:20px 0 40px}.downloads{display:flex;gap:14px;flex-wrap:wrap;margin-top:12px}
@media(max-width:800px){.grid,.chartgrid{grid-template-columns:1fr;gap:20px}.facts{grid-template-columns:1fr;gap:17px}.method{grid-template-columns:42px 1fr}.method svg{width:42px;height:42px}section,#methods{padding:30px 0}nav{gap:14px}.chartgrid{gap:30px}.courts{grid-template-columns:repeat(2,minmax(0,1fr));column-gap:16px}}
@media(max-width:570px){#paperInfo{grid-template-columns:1fr}.courts{gap:12px}.court .row{display:grid;gap:2px}.court .row b{font-size:.88rem}.court .row output,.court .caption{font-size:.8rem}.court svg{max-height:138px}.court{padding-top:8px}header{padding:16px 0}nav a{font-size:.85rem}.controls{position:sticky;bottom:0;background:var(--night);padding:12px 0;z-index:1}.showcase .tools{gap:7px}.showcase select{padding:5px}.barRow{grid-template-columns:110px 1fr 55px;font-size:.85rem;gap:6px}.controls output{font-size:.9rem}.showcase .tools button{padding:6px 8px}.method .small{font-size:.89rem}.tools{gap:5px}button{padding:8px 10px}.showcase .row{gap:9px}}
</style>
</head>
<body>
<main>
<header><div class="brand"><svg width="30" height="30" viewBox="0 0 30 30" aria-hidden="true"><path d="M2 21 10 11 18 19 26 8" fill="none" stroke="#234cb5" stroke-width="2.5"/><circle cx="26" cy="8" r="4" fill="#234cb5"/><path d="M16 25h12" stroke="#173534" stroke-width="4"/></svg>World Model Lab</div>
<nav><a href="#methods">Methods</a><a href="#benchmark">Benchmark</a><a href="#replays">Replays</a><a href="#results">Graphs</a></nav></header>
<section id="methods">
<div class="label">Pong</div>
<h1>When does imagining<br> help you <em>catch a ball?</em></h1>
<p class="lead">A paddle has six moves to meet a bouncing ball. Four agents play. Two learn which move to make through reinforcement learning (RL). Two use model predictive control (MPC) to plan before each move.</p>
<div class="grid">
<article class="method" style="--c:#b45320">
<svg viewBox="0 0 52 52" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M13 16a16 16 0 1 1-3 15M12 7v11h11"/><path d="M20 32v-5m6 5V18m6 14v-9" stroke-width="3"/></svg>
<div><h3>Model-free RL</h3><p>It learns a score for each move by replaying past rounds. During a game it looks up the scores for this situation and takes the best move.</p></div></article>
<article class="method" style="--c:#3054c4">
<svg viewBox="0 0 52 52" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="27" r="4"/><path d="M16 26 35 12M16 27h19M16 28l19 12" stroke-dasharray="4 3"/><circle cx="39" cy="12" r="3"/><circle cx="39" cy="27" r="3" fill="currentColor"/><circle cx="39" cy="41" r="3"/></svg>
<div><h3>Model-based RL</h3><p>It learns how the ball and paddle move. It uses that model to practice new rounds, then plays using the same kind of score table as the first agent.</p></div></article>
<article class="method" style="--c:#79549b">
<svg viewBox="0 0 52 52" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M7 12h38M7 40h38M9 30l15-18 16 19"/><circle cx="9" cy="30" r="3" fill="currentColor"/><path d="M42 23v13" stroke-width="4"/></svg>
<div><h3>Known MPC</h3><p>It gets the exact rules. It checks possible futures, takes one move and plans again. This shows what a planner can achieve with perfect physics.</p></div></article>
<article class="method" style="--c:#007463">
<svg viewBox="0 0 52 52" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M7 12h38M7 40h38M9 30l15-18 16 19" stroke-dasharray="4 3"/><circle cx="9" cy="30" r="3" fill="currentColor"/><path d="M42 23v13" stroke-width="4"/></svg>
<div><h3>Learned MPC</h3><p>It uses the same search with rules learned from practice. If it never saw a move work, it may wrongly predict that the paddle will stay still.</p></div></article>
</div>
</section>
<section id="benchmark">
<div class="label">Benchmark</div><h2>One test for every policy</h2>
<p>A policy is the rule an agent uses to choose a move. The ball travels one lane per turn and bounces at lanes 0 and 8. The paddle can go up one lane, go down one lane or stay still.</p>
<div class="facts">
<article><b>48 practice moves</b><p>The three learners see the same eight random rounds of six moves. Known MPC needs no training.</p></article>
<article><b>16 test starts</b><p>Each agent plays the same 16 starting positions held out of training. A catch counts only if the lanes match on move six.</p></article>
<article><b>1,600 attempts</b><p>We repeat training 100 times with different random choices. Each time we reuse the 16 test starts.</p></article>
</div>
<p><strong>We rank by catch rate</strong> — catches divided by attempts. We also measure how performance changes with more practice and how many predictions each planner makes per move.</p>
<details><summary>What stays the same?</summary><p>Both RL agents update their scores 240 times. They first use 48 observed moves. For the other 192 updates, one replays those observations and the other simulates new moves. Both use zero for unknown scores and stay still on a tie when staying is among the best moves. Both stay still on the first move of every unseen test start.</p>
<p>Both MPC agents search through move six, reusing identical futures within a decision. We match real practice data across learners. Search takes additional computation. A model call counts one predicted step during play. Zero calls still requires a score lookup.</p></details>
</section>
<section id="variants"><div class="label">Other models</div><h2>Two changes to learned MPC</h2>
<div class="grid"><article><h3>Joint MPC</h3><p>Learned MPC remembers ball and paddle motion separately. Joint MPC stores the whole situation together. A move learned with the ball in lane 3 may be missing when the ball is in lane 4.</p></article>
<article><h3>Edge practice</h3><p>Only the final practice round changes. The paddle starts in the same place, visits the nearest wall, then turns back. Can it learn a rare move without taking extra steps?</p></article></div>
<details><summary>Four dials for reading a model</summary>
<p>Choose a method and ask four questions about it. The eight published systems below are reading examples. Only the six Pong policies appear in the tests.</p>
<label for="design">Method </label><select id="design"></select><div id="paperInfo"></div><div id="source"></div></details>
</section>
<section id="replays"><div class="label">Recorded play</div><h2>Watch the same ball six ways</h2>
<p>Press play to run all six policies together. The ball travels from left to right. Watch when each paddle starts moving.</p>
<div class="showcase">
<div class="row"><div class="tools"><button id="sampleA">Imagined practice wins</button><button id="sampleB">Replay wins</button><button id="sampleC">Edge test</button></div>
<div class="tools"><label>Seed <select id="seed"></select></label><label>Start <select id="start"></select></label></div></div>
<div class="legend"><span><b>●</b> Ball</span><span>▮ Paddle</span><span>Seed selects the practice rounds.</span></div>
<div id="courts" class="courts"></div>
<div class="controls"><button id="play">Play all</button><input id="tick" type="range" min="0" max="6" step="1" value="0" aria-label="Move for all six agents"><output id="clock" for="tick">Move 0 of 6</output></div>
<p id="story" class="small" aria-live="polite"></p>
</div>
<p class="small" style="margin-top:12px">The first two examples compare the RL agents. The edge test compares learned MPC before and after changing the last practice round. Each example comes from the 48-move benchmark.</p>
</section>
<section id="results">
<div class="label">Results</div><h2>Which approach catches more?</h2>
<p>Each bar averages 100 training runs. The first four are the main comparison. The last two show what changed when we adjusted the model or its practice.</p>
<div class="chartgrid">
<figure><h3>Catch rate</h3><figcaption class="small">Higher is better · 48 practice moves</figcaption><div class="bars" id="rates"></div></figure>
<figure><h3>Predictions per move</h3><figcaption class="small">Lower means fewer calls during play</figcaption><div class="bars" id="cost"></div></figure>
</div>
<div class="result"><p id="takeaway"></p></div>
<h3 style="margin-top:32px">How much practice does each method need?</h3>
<p class="small">Each point uses the same 100 seeds. The dashed purple line shows known MPC, which requires no training. Each step along the horizontal axis gives the learners four times as much practice. Select a method to hide or show its line.</p>
<div class="legend" id="keys" style="margin:14px 0"></div>
<svg id="curve" role="img" aria-label="Catch rate versus environment moves at five budgets. Exact values are in the table below."></svg>
<div class="tools" id="budgets" aria-label="Select a training budget"></div><p id="budgetText"></p>
<details><summary>Check the numbers and download the data</summary>
<div class="scroll"><table><thead id="tHead"></thead><tbody id="tBody"></tbody></table></div>
<p class="small" style="margin-top:12px">Columns show real practice moves. Known MPC always uses the exact rules. Edge practice was tested only at 48 moves. For a simple baseline, a paddle that never moves catches one of the 16 starts (6.25%). The same starts recur, so the 1,600 attempts per method represent 100 training runs. The results apply to this small, fully visible task.</p><div class="downloads"><a id="raw" download="followup.csv">Per-run results CSV</a><a id="agg" download="summary.csv">Graph data CSV</a></div>
</details></section>
<section id="conclusion"><h2>Conclusion</h2>
<p style="margin-top:14px">Can a paddle get more out of the same 48 practice moves? In Pong, imagined practice produced 55 more catches than replay across 1,600 attempts. It helped on 43 of 100 training seeds, tied on 54 and hurt on 3.</p>
<p style="margin-top:14px">The agent that practiced in the model caught 11.4% of the balls. The agent that used the same model to plan during play caught 77.8%, but it needed about 37.5 predictions per move.</p>
<p style="margin-top:14px">What the paddle practiced mattered too. Replacing one random round with a trip to the wall gave the planner 67 more catches. We chose that drill by hand. Could the agent figure out which move it needs to practice on its own?</p>
</section>
<footer><span>World Model Lab · Pong</span><a href="#methods">Back to methods</a></footer>
</main>
<script>
const DATA=__DATA__;
const papers=[
['Dreamer','1912.01603','Compact recurrent state with stochastic variables','Latent dynamics and rewards, with image reconstruction during learning','Agent actions','Train an actor and critic on imagined trajectories.'],
['IRIS','2209.00588','Discrete image tokens','A transformer predicts future tokens, rewards and episode endings.','Game actions','Train a policy in the learned simulator.'],
['DIAMOND','2405.12399','Recent frames in pixel space','Denoise a future frame conditioned on history.','Game actions','Use simulated experience to train an actor and critic.'],
['Genie','2402.15391','Discrete video tokens','Generate the next observation in an interactive environment.','Latent actions inferred from video during training','A user steers the generated scene. The generator supplies no task policy.'],
['DINO-WM','2411.04983','Frozen visual patch features','Forecast future patch features.','Candidate control sequences','Plan toward a goal image by comparing predicted and target features.'],
['JEPA-WM','2512.24497','Visual embeddings in the JEPA-WMs study','Predict future representations given controls.','Candidate action sequences','Search for actions that bring predicted features near a goal. The paper studies a family of designs.'],
['LeWorldModel','2603.19312','Embeddings learned end to end from pixels','Predict the next embedding with a regularizer that encourages a Gaussian distribution.','Candidate controls','Plan in the learned embedding space.'],
['V-JEPA 2-AC','2506.09985','Pretrained video features','Predict future features after action-conditioned post-training.','Robot controls and state','Plan robot actions toward visual goals.']
];
const $=id=>document.getElementById(id);
const names=['Model-free RL','Model-based RL','Known MPC','Learned MPC','Joint MPC','Edge practice'];
const colors=['#b45320','#3054c4','#79549b','#007463','#976a10','#49748a'];
const pct=n=>(n+1e-9).toFixed(1)+'%';
const press=(el,yes)=>el.setAttribute('aria-pressed', String(yes));
const options=(el,items)=>items.forEach(([value,label])=>el.add(new Option(label,value)));
const trigger=(el,fn)=>el.addEventListener('click',fn);
const seeds=Object.keys(DATA.runs);
const sizes=Object.keys(DATA.curve).map(Number);
const labels=['State · What can it see?','Prediction · What does it estimate?','Action · What can it try?','Decision · How does it choose?'];
const visible='Ball lane, direction, paddle lane and moves left. Direction tells it where the ball goes next.';
const moves='Move up, move down or stay. Each choice affects the paddle. The ball keeps moving on its own.';
const split='Two learned tables predict ball motion and paddle motion separately. An unknown component stays still in the prediction.';
const search='Try every remaining move sequence, take the first step of a winning plan and repeat. If all moves look equally good, prefer staying still.';
const dials=[
 [visible,'A score for each move, learned from past rewards. It does not predict the next positions.',moves,'Look up the scores learned from real rounds and their replays. Pick the highest.'],
 [visible,split,'During extra practice it tries random moves inside the learned model. Each simulated round begins at a recorded starting position.','Look up the scores learned from real and imagined rounds. The simulator is only needed during practice.'],
 [visible,'The exact next position and direction using the supplied rules, including wall bounces.',moves,search],
 [visible,split,moves,search],
 [visible,'One table predicts everything at once. It needs up to 432 entries. Separate tables need only 43.','Each choice needs a matching entry for both the ball and the paddle. Missing combinations appear to freeze them both.',search],
 [visible,split,'In its last practice round it visits the nearer wall and reverses. During testing the three moves stay the same.',search]
];
for(const [group,list,offset] of [['Pong',names,0],['Published models',papers.map(p=>p[0]),6]]){
 const el=document.createElement('optgroup');el.label=group;
 list.forEach((name,i)=>el.append(new Option(name,i+offset)));$('design').append(el)
}
function explain(){
 const i=+$('design').value, paper=papers[i-6], values=paper?paper.slice(2):dials[i];
 $('paperInfo').innerHTML=labels.map((q,j)=>'<div><b>'+q+'</b><p>'+values[j]+'</p></div>').join('');
 $('source').innerHTML=paper?'<a href="https://arxiv.org/abs/'+paper[1]+'">Read the original paper</a>':'<a href="#replays">Watch all six policies</a>';
}
$('design').onchange=explain;explain();

// Replay exact recorded actions. Only the drawing between adjacent ticks is interpolated.
const examples=[[1000,6],[1093,7],[1000,3]];
let seed=1000,start=6,frame=0,animation=null;
options($('seed'),seeds.map(s=>[s,s]));options($('start'),DATA.starts.map((_,i)=>[i+1,String(i+1).padStart(2,'0')]));
$('courts').innerHTML=names.map((name,i)=>'<article class="court"><div class="row"><b>'+name+'</b><output id="out'+i+'"></output></div><svg viewBox="0 0 340 174" role="img" aria-label="'+name+' playing Pong" id="court'+i+'"></svg><div class="caption" id="lanes'+i+'"></div></article>').join('');
const boards=names.map((_,i)=>[$('court'+i),$('out'+i),$('lanes'+i)]);
function trace(seed,start,i){
 const pos=start-1;
 return [DATA.balls[pos].split('').map(Number),[DATA.starts[pos],...DATA.runs[seed][i].slice(pos*6,pos*6+6).split('').map(Number)]];
}
const X=t=>30+48*t,Y=n=>155-17*n;
const grid=Array.from({length:9},(_,n)=>'<path d="M21 '+Y(n)+'H332" stroke="#33534d"/><text x="1" y="'+(Y(n)+4)+'" fill="#bad0c8" font-size="11">'+n+'</text>').join('')+'<path d="M21 8H332M21 164H332" stroke="#7f9c91" stroke-width="2"/>';
let paths=[];
function draw(){
 const k=Math.floor(frame),frac=frame-k;
 const at=arr=>arr[k]+frac*((arr[k+1]??arr[k])-arr[k]);
 $('tick').value=k;$('clock').textContent='Move '+k+' of 6';
 $('play').textContent=animation!==null?'Pause':k===6?'Replay':'Play all';
 boards.forEach(([svg,status,info],i)=>{
   const [ball,pad]=paths[i],caught=ball[6]===pad[6];
   const points=ball.slice(0,k+1).map((v,j)=>X(j)+','+Y(v)).concat(X(frame)+','+Y(at(ball))).join(' ');
   svg.innerHTML=grid+'<polyline fill="none" points="'+points+'" stroke="#bbea81" stroke-width="1.6" stroke-dasharray="4 5" opacity=".7"/><rect x="322" width="7" rx="3.5" height="16" fill="#fff" y="'+(Y(at(pad))-8)+'"/><circle cx="'+X(frame)+'" cy="'+Y(at(ball))+'" r="5.7" fill="#c5ef84" stroke="#10322f"/>';
   status.textContent=k===6?(caught?'Caught':'Missed'):k===0?'Ready':pad[k]===pad[k-1]?'Stay':pad[k]>pad[k-1]?'Up':'Down';
   status.style.color=k!==6?'#c8dcd5':caught?'#c5ef84':'#ffba95';
   info.innerHTML='<span>Ball '+ball[k]+'</span><span>Paddle '+pad[k]+'</span>';
 });
}
function pause(){if(animation!==null)cancelAnimationFrame(animation);animation=null}
function play(){
 if(animation!==null){pause();draw();return}
 if(frame>=6)frame=0;
 const origin=performance.now()-frame*700;
 function step(now){
   frame=Math.max(0,Math.min(6,(now-origin)/700));
   animation=frame<6?requestAnimationFrame(step):null;
   draw()
 }
 animation=requestAnimationFrame(step);draw()
}
function loadCase(s,n){
 pause();seed=+s;start=+n;frame=0;$('seed').value=seed;$('start').value=start;
 paths=names.map((_,i)=>trace(seed,start,i));
 const demo=examples.findIndex(x=>x[0]===seed&&x[1]===start);
 ['sampleA','sampleB','sampleC'].forEach((id,i)=>press($(id),demo===i));
 $('story').textContent=['Compare the first two paddles when the ball bounces.','Watch the two RL agents. Here, the extra simulated practice hurt.','Compare learned MPC with edge practice. The first planner has never seen the paddle go from lane 7 to 8.'][demo]||'All six agents see the same ball. Only the last position counts.';
 draw()
}
['sampleA','sampleB','sampleC'].forEach((id,i)=>trigger($(id),()=>{loadCase(...examples[i]);play()}));
$('seed').onchange=()=>loadCase($('seed').value,start);
$('start').onchange=()=>loadCase(seed,$('start').value);
$('tick').oninput=()=>{pause();frame=+$('tick').value;draw()};
trigger($('play'),play);loadCase(seed,start);

// The main bars and the learning curve use the same 100 seeds.
function bars(field,scale){
 return DATA.summary.map((s,i)=>'<div class="barRow"><span>'+names[i]+'</span><div class="bar"><i style="--c:'+colors[i]+';width:'+s[field]/scale*100+'%"></i></div><strong>'+(field==='catch'?pct(s.catch):s.calls.toFixed(1))+'</strong></div>').join('')
}
$('rates').innerHTML=bars('catch',100);$('cost').innerHTML=bars('calls',45);
const [free,based,known,learned,joint,edge]=DATA.summary;
$('takeaway').innerHTML='<strong>Imagined practice added '+(based.wins-free.wins)+' catches</strong> across 1,600 attempts. Learned MPC caught '+pct(learned.catch)+' but needed '+learned.calls.toFixed(1)+' predictions per move. Practicing the edge raised that catch rate to '+pct(edge.catch)+'.';
const enabled=[true,true,true,true,true];let selected=8;
function graph(){
 const w=Math.max(300,Math.min(880,$('curve').clientWidth||680)),H=285;
 $('curve').setAttribute('viewBox','0 0 '+w+' '+H);
 const x=i=>48+(w-80)*i/4,y=v=>226-2.02*v;
 let g='<g font-size="13" font-family="system-ui" fill="#475e5c">';
 for(let n=0;n<=100;n+=25)g+='<text x="39" y="'+(y(n)+4)+'" text-anchor="end">'+n+'%</text><path d="M48 '+y(n)+'H'+(w-24)+'" stroke="#ccd6cf"/>';
 sizes.forEach((n,i)=>{
  g+='<text x="'+x(i)+'" y="249" text-anchor="middle">'+(6*n).toLocaleString('en-US')+'</text>';
  if(n===selected)g+='<path d="M'+x(i)+' 15V226" stroke="#7e918d" stroke-dasharray="4 4"/>';
 });
 g+='<text x="'+(w/2)+'" y="278" text-anchor="middle">Real practice moves</text></g>';
 for(const i of [2,3,4,0,1]){
   if(!enabled[i])continue;
   const coords=sizes.map((n,j)=>[x(j),y(DATA.curve[n][i].catch)]);
   g+='<polyline points="'+coords.map(p=>p.join(',')).join(' ')+'" stroke="'+colors[i]+'" fill="none" stroke-width="2.8" stroke-dasharray="'+['none','none','3 4','none','8 4'][i]+'"/>';
   coords.forEach(([a,b],j)=>{g+='<circle cx="'+a+'" cy="'+b+'" r="'+(sizes[j]===selected?5:3.5)+'" fill="'+colors[i]+'" stroke="#faf9f4"><title>'+names[i]+' · '+pct(DATA.curve[sizes[j]][i].catch)+'</title></circle>'})
 }
 $('curve').innerHTML=g;
 $('budgetText').textContent='At '+(6*selected).toLocaleString('en-US')+' practice moves, '+DATA.curve[selected].map((s,i)=>enabled[i]?names[i]+' '+pct(s.catch):'').filter(Boolean).join(' · ')+'.';
}
names.slice(0,5).forEach((name,i)=>{
 let b=document.createElement('button');b.textContent=name;b.style.setProperty('--c',colors[i]);press(b,true);
 trigger(b,()=>{if(enabled[i]&&enabled.filter(Boolean).length===1)return;enabled[i]=!enabled[i];press(b,enabled[i]);graph()});$('keys').append(b)
});
function setBudget(n){selected=n;[...$('budgets').children].forEach((el,i)=>press(el,sizes[i]===n));graph()}
sizes.forEach(n=>{let b=document.createElement('button');b.textContent=(6*n).toLocaleString('en-US')+' moves';trigger(b,()=>setBudget(n));$('budgets').append(b)});
setBudget(8);window.addEventListener('resize',graph);
$('tHead').innerHTML='<tr><th>Policy</th>'+sizes.map(n=>'<th>'+n*6+'</th>').join('')+'</tr>';
$('tBody').innerHTML=names.map((name,i)=>'<tr><td>'+name+'</td>'+sizes.map(n=>'<td>'+(i===5?(n===8?pct(edge.catch):'—'):pct(DATA.curve[n][i].catch))+'</td>').join('')+'</tr>').join('');
const table=['method,budget_moves,observed_training_moves,catches,attempts,catch_percent,sd_points,predictions_per_move'];
sizes.forEach(n=>(n===8?DATA.summary:DATA.curve[n]).forEach((s,i)=>table.push([names[i],n*6,i===2?0:n*6,s.wins,1600,s.catch,s.sd,s.calls].join(','))));
for(const [el,csv] of [['agg',table.join('\n')],['raw',DATA.csv]])$(el).href=URL.createObjectURL(new Blob([csv],{type:'text/csv;charset=utf-8'}));
</script></body></html>
