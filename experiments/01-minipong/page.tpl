<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>The World Model Atlas · 01</title>
<style>
*{box-sizing:border-box}body{background:#f5f4ef;color:#1c2828;font:16px/1.48 system-ui,sans-serif;margin:0}main{max-width:1140px;margin:auto;padding:0 5% 42px}header,nav,.flex{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}header{border-bottom:1px solid #b9bfbb;padding:22px 0}nav{gap:20px;font-size:14px}a{color:inherit;text-underline-offset:4px}nav a{text-decoration:none}header b{letter-spacing:-.6px}.mono,small,button,.tag{font:600 12px/1.5 ui-monospace,monospace;letter-spacing:.035em}small,.tag{text-transform:uppercase}.tag{color:#244bd1}section{padding:44px 0;border-bottom:1px solid #b9bfbb}h1,h2,h3,p{margin:0}h1,h2{font:normal clamp(45px,6.4vw,82px)/1.02 Georgia,serif;letter-spacing:-.055em;margin:16px 0 18px}h2{font-size:clamp(33px,4vw,47px)}p{max-width:710px;color:#465351;margin:10px 0}.hero,.cols{display:grid;grid-template-columns:1.18fr 1fr;gap:40px;align-items:center}em{color:#224cda}button,.download{color:inherit;border:1px solid #b6beb8;border-radius:6px;background:transparent;padding:8px 12px;cursor:pointer;letter-spacing:0}button:hover,.download:hover{border-color:currentColor}button[aria-pressed=true],.primary{background:#254bda;color:white;border-color:#254bda}.surface{background:#fffef9;border:1px solid #d5d8d0;border-radius:14px;padding:22px}.plot{background:#162d2c;border-radius:15px;padding:22px;color:#e0efe8}.plot svg{display:block;width:100%;margin:15px 0}.plot button{border-color:#7e9590}.plot button[aria-pressed=true]{background:#c1f57c;color:#142522;border-color:#c1f57c}input{width:100%;accent-color:#b0ef63}.faint{font-size:14px;color:#576662}.choices{display:flex;gap:5px;flex-wrap:wrap}.metric{display:grid;grid-template-columns:130px 1fr 66px;align-items:center;gap:10px;margin-top:16px;font-size:14px}.metric b{text-align:right;font-variant-numeric:tabular-nums}.track{height:15px;background:#e9eae4;border-radius:3px;overflow:hidden}.bar{height:100%;background:#2650d6}.metric:nth-child(4) .bar{background:#91a89d}.metric:nth-child(5) .bar{background:#c97038}.cols{align-items:start;grid-template-columns:1.23fr 1fr;gap:25px;margin-top:22px}.hint{background:#ecebe3;border-radius:10px;padding:18px}.hint p{font-size:15px}summary{cursor:pointer;font-weight:600;padding:15px 0 5px}table{border-collapse:collapse;width:100%;font-size:14px;text-align:right;font-variant-numeric:tabular-nums}th,td{border-bottom:1px solid #dadcd5;padding:10px 3px}th:first-child,td:first-child{text-align:left}#models{display:grid;grid-template-columns:1fr 1fr;gap:7px}#models button{text-align:left}dt{font:600 12px monospace;color:#52635f;text-transform:uppercase}dd{margin:2px 0 13px}.download{display:inline-block;text-decoration:none;font-size:14px;margin:15px 4px 0 0}footer{margin-top:20px}h3{font-size:21px;letter-spacing:-.03em}button:focus-visible,a:focus-visible{outline:3px solid #e89745;outline-offset:2px}
@media(max-width:810px){.cols,.hero{grid-template-columns:1fr;gap:20px}.plot{padding:17px}.metric{grid-template-columns:104px 1fr 54px;gap:6px;font-size:13px}.surface{padding:15px}section{padding:30px 0}.choices button{padding:7px 9px}header{padding:14px 0}table{font-size:12px}nav{font-size:13px}}
button{font-size:14px}#time{cursor:pointer}.plot .flex{gap:8px}@media(max-width:500px){.plot button{padding:7px 8px}nav{gap:14px}}
</style><main>
<header><b>◒ &nbsp; The World Model Atlas</b><nav><a href="#lab">Replay</a><a href="#runs">Results</a><a href="#map">Eight models</a><a href="https://github.com/WorldModelLab/Atlas">GitHub</a></nav></header>
<section id="lab" class="hero"><div><div class="tag">Experiment 01 &nbsp; / &nbsp; MiniPong</div>
<h1>It saw the ball.<br><em>Why did it miss?</em></h1>
<p>Six ticks. Nine lanes. One point if the paddle meets the ball on the last tick.</p>
<p>This planner knew where the ball would land. It had never seen the paddle move from lane 7 to 8, so it assumed the paddle would stay in 7. Every plan looked hopeless.</p>
<p><b>Supply that one move.</b> Watch when the planner starts moving.</p>
</div>
<div class="plot"><div class="flex"><small>Seed 00 · Start 03</small><small id="score"></small></div><svg viewBox="0 0 360 225" role="img" aria-label="Recorded ball and paddle lanes over six ticks" id="replay"></svg>
<div class="flex"><small>● &nbsp;Ball &nbsp; ▬ &nbsp;Paddle</small><small id="tick"></small></div>
<input id="time" type="range" min="0" max="6" value="6" aria-label="Replay tick">
<div class="flex" style="margin-top:12px"><div class="choices"><button id="orig">Original</button><button id="repair">Add 7 → 8</button></div><button id="play">▶ Replay</button></div></div></section>
<section id="runs"><div class="tag">Measured results &nbsp; / &nbsp; 20 training seeds</div><h2>How much experience is enough?</h2>
<p>Each learner gets the same random episodes. We test on 16 fixed starts outside the training set. Change the training budget to compare catch rates.</p>
<div class="cols"><div class="surface"><div class="flex"><small>Episodes</small><div id="budgets" class="choices"></div></div><div id="bars" aria-live="polite"></div>
<p class="faint" id="cost"></p></div><div class="hint"><h3 id="gap"></h3><p id="lesson"></p><p>The split model remembers ball motion and paddle motion separately. It can reuse a move in a new situation. The joint model needs to have seen the whole combination.</p><small>43 possible keys vs 432</small></div></div>
<details><summary>Protocol, variability and compute</summary>
<p>Each seed produces a log of 512 random six-step episodes. Smaller budgets use prefixes. Of 80 possible starts, one paddle position per ball phase is reserved for testing. The state includes ball lane, direction, paddle lane and time left. All starts are solvable.</p>
<p><b>Q replay</b> learns action values from real examples plus four extra replay episodes per logged episode. <b>Imagined Q</b> spends the same extra updates on random trajectories from the split model. Both process episodes backward. Unseen states have zero values, so both stay still on the first tick of every test start.</p>
<p><b>Learned MPC</b> searches to the deadline using the split model and replans each tick. <b>Known MPC</b> has privileged access to the true dynamics and needs no data. <b>Joint MPC</b> changes only the learned transition table. Missing entries hold still. Ties favor staying, then moving toward lane zero.</p>
<p>Every learner knows the reward. Splitting the table gives the planner a correct assumption about this task. Compute varies. The figures below use sample standard deviations across logs and count model transitions during planning. The 16 starts repeat across seeds.</p><table><thead><tr><th>Method</th><th>SD (pp)</th><th>Q updates</th><th>Calls / move</th></tr></thead><tbody id="stats"></tbody></table>
<a class="download" id="csv" download="results.csv">Download results</a><a class="download" id="diag" download="diagnostics.csv">Download diagnostics</a></details></section>
<section><div class="tag">Error analysis &nbsp; / &nbsp; 8 episodes</div><h2>Which mistake costs more?</h2><div class="cols" style="margin-top:0"><div>
<p>Replace just one part of the split model with the true rule. Fixing the paddle raised catches by <b>15.6 percentage points</b>. Fixing the ball raised them by <b>3.8 points</b>.</p>
<p class="faint">This check gives the planner extra information. The replay above shows one selected failure and a single corrected entry. This table replaces whole components and averages across all 20 logs.</p>
</div><div><table><thead><tr><th>Dynamics</th><th>Next state</th><th>Catch</th></tr></thead><tbody id="repairs"></tbody></table><p class="faint">Next-state accuracy uses all 432 possible keys. Catch rate uses the 16 reserved starts.</p></div></div></section>
<section id="map"><div class="tag">Paper guide &nbsp; / &nbsp; From learning to acting to imagining</div><h2>Eight models, four questions.</h2>
<p>Use these four dials to read the papers. These systems have different jobs. The experiment above uses small lookup tables and measures none of these checkpoints.</p>
<div class="cols"><div><div id="models"></div><p class="faint">A renderer shows a possible future. A simulator predicts how actions change it. A planner chooses what to do. One system can serve more than one role.</p><a href="https://pods.vizuara.ai/courses/build-a-world-model/what-is-a-world-model/article">Vizuara’s introduction</a></div><div class="surface" id="paper" aria-live="polite"></div></div></section>
<footer class="flex"><small>World Model Atlas &nbsp; / &nbsp; Pilot 01</small><a href="#lab">Back to replay</a></footer></main>
<script>
const data=__DATA__, $=s=>document.getElementById(s),pct=x=>(x*100+1e-9).toFixed(1)+'%', avg=x=>x.reduce((a,b)=>a+b,0)/x.length;
let patch=0,t=6,timer;
function draw(){
 const paths=data.paths[patch],x=i=>26+i*38,y=i=>179-18*i;
 $('orig').setAttribute('aria-pressed',patch===0);$('repair').setAttribute('aria-pressed',patch===1);
 $('score').textContent=t===6?(paths[t][0]===paths[t][1]?'Caught':'Missed'):'In motion';
 $('score').style.color=t<6?'white':patch?'#c1f57c':'#ffad83';
 $('tick').textContent='Tick '+t+' / 6';$('time').value=t;
 let s='';
 for(let i=0;i<9;i++)s+='<path d="M10 '+y(i)+'H350" stroke="#37504b"/><text fill="#b3c4be" x="0" y="'+(y(i)+4)+'" font-size="10">'+i+'</text>';
 paths.slice(0,t+1).forEach(([b,p],i)=>{let X=26+i*51;
 if(i)s+='<path stroke="#c1f57c" stroke-width="1.5" stroke-dasharray="3 4" d="M'+(X-51)+' '+y(paths[i-1][0])+' L'+X+' '+y(b)+'"/>';
 s+='<g opacity="'+(i===t?1:.45)+'"><rect x="'+(X-13)+'" y="'+(y(p)-2.5)+'" width="26" height="5" rx="2" fill="#fff"/><circle cx="'+X+'" cy="'+y(b)+'" r="5.5" stroke="#162d2c" fill="#c1f57c"/></g><text x="'+X+'" y="213" fill="#b3c4be" font-size="11" text-anchor="middle">'+i+'</text>'});
 $('replay').innerHTML=s;
}
function play(p){clearInterval(timer);patch=p;if(matchMedia('(prefers-reduced-motion: reduce)').matches){t=6;draw();return}t=0;draw();timer=setInterval(()=>{t++;draw();if(t===6)clearInterval(timer)},430)}
$('play').onclick=()=>play(patch);$('orig').onclick=()=>play(0);$('repair').onclick=()=>play(1);$('time').oninput=e=>{clearInterval(timer);t=+e.target.value;draw()};draw();
const names=['Q replay','Imagined Q','Learned MPC','Known MPC','Joint MPC'];
function pick(n){
 [...$('budgets').children].forEach(b=>b.setAttribute('aria-pressed',+b.textContent===n));
 const sets=names.map(name=>data.r.filter(r=>r.episodes===n&&r.method===name)),means=sets.map(s=>avg(s.map(r=>r.hit_rate)));
 $('bars').innerHTML=names.map((name,i)=>'<div class="metric"><span>'+name+'</span><div class="track"><div class="bar" style="width:'+pct(means[i])+'"></div></div><b>'+pct(means[i])+'</b></div>').join('');
 $('stats').innerHTML=sets.map((s,i)=>'<tr><td>'+names[i]+'</td><td>'+(100*Math.sqrt(s.reduce((a,b)=>a+(b.hit_rate-means[i])**2,0)/(s.length-1))).toFixed(1)+'</td><td>'+s[0].q_updates+'</td><td>'+avg(s.map(r=>r.model_calls_per_move)).toFixed(1)+'</td></tr>').join('');
 $('cost').textContent=n*6+' real steps per log. Learned MPC used '+avg(sets[2].map(r=>r.model_calls_per_move)).toFixed(1)+' model calls per move. Known MPC uses the true rules.';
 $('gap').textContent='Split vs joint · '+((means[2]-means[4])*100+1e-9).toFixed(1)+' pp';
 $('lesson').textContent='The split model beat the joint model in '+sets[2].filter((r,i)=>r.hit_rate>sets[4][i].hit_rate).length+' of 20 paired runs at this budget. The gap is measured in percentage points.';
}
for(let n of [2,8,32,128,512]){let b=document.createElement('button');b.textContent=n;b.onclick=()=>pick(n);$('budgets').append(b)}pick(8);
for(let v of ['joint','split','true ball','true paddle','both true']){let g=data.d.filter(r=>r.variant===v);$('repairs').innerHTML+='<tr><td>'+v+'</td><td>'+pct(avg(g.map(r=>r.exact_next)))+'</td><td>'+pct(avg(g.map(r=>r.hit_rate)))+'</td></tr>'}
for(let [id,key] of [['csv','r'],['diag','d']]){let s=data[key+'Raw'];$(id).href=URL.createObjectURL(new Blob([s],{type:'text/csv'}))}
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
function read(i){let p=papers[i];[...$('models').children].forEach((b,j)=>b.setAttribute('aria-pressed',i===j));$('paper').innerHTML='<h3>'+p[0]+'</h3><dl>'+['01 · What is the state?','02 · What does it predict?','03 · How do actions enter?','04 · Who decides?'].map((q,j)=>'<dt>'+q+'</dt><dd>'+p[j+2]+'</dd>').join('')+'</dl><a href="https://arxiv.org/abs/'+p[1]+'">Read the paper</a>'}
papers.forEach((p,i)=>{let b=document.createElement('button');b.textContent=p[0];b.onclick=()=>read(i);$('models').append(b)});read(0);
</script></html>
