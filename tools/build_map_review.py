"""Build an offline map comparison from Godot's actual rendered captures."""
import argparse
import json
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CAPTURE = ROOT / ".godot/world-quality"
OUTPUT = ROOT / "build/world-review"

HTML = r'''<!doctype html><html lang="zh-CN"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Cozy Zone 地图制作检查</title>
<style>
:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#161d1b;color:#e7e8dc;font:15px/1.6 system-ui,sans-serif}header,main{max-width:1380px;margin:auto;padding:24px}h1{font-size:28px;margin:0}p{color:#b8c4ba;max-width:90ch}nav{display:flex;gap:12px;align-items:center;flex-wrap:wrap;margin:20px 0}select,button{font:inherit;background:#2d4037;color:inherit;border:1px solid #627366;border-radius:8px;padding:8px 14px}button[aria-pressed=true]{background:#526b47}.stage{position:relative;aspect-ratio:16/9;background:#303330;border:1px solid #627366;border-radius:12px;overflow:hidden}.stage img{position:absolute;inset:0;width:100%;height:100%;object-fit:contain;image-rendering:pixelated}.stage #new{clip-path:inset(0 0 0 50%)}.stage svg{position:absolute;inset:0;width:100%;height:100%;pointer-events:none}.label{position:absolute;top:10px;padding:4px 9px;background:#17251be8;border-radius:5px}.left{left:12px}.right{right:12px}input[type=range]{width:100%;accent-color:#b4cf8b;margin:18px 0}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:18px}.card{background:#202d26;padding:18px;border:1px solid #40594a;border-radius:12px}.card h2{font-size:17px;margin:0 0 12px}ul{margin:0;padding-left:20px}#detail{position:static;display:block;width:100%;height:auto;border-radius:8px}.note{color:#d5ba8c}a{color:#c5df9e}
</style><header><h1>全地图制作检查</h1><p>画面来自 Godot 实机。拖动滑块比较本轮改造前后，打开标记检查出生点和出口。正常镜头、路线检查和网络验证分别记录，截图不代替首次探索与实际游玩体验验收。</p><p id="validation" class="note"></p></header><main>
<nav><label>地图 <select id="map"></select></label><button id="markers" aria-pressed="false">显示出口与出生点</button><span id="meta"></span></nav>
<div class="stage"><img id="old" alt="本轮修改前的地图总览"><img id="new" alt="本轮修改后的地图总览"><svg id="overlay" viewBox="0 0 1280 720"></svg><span class="label left">改造前</span><span class="label right">当前版本</span></div>
<label>前后对照 <input id="split" type="range" min="0" max="100" value="50"></label>
<section><div class="card"><h2>正常镜头</h2><img id="detail" alt="正常游玩镜头截图"></div><div class="card"><h2>出口</h2><ul id="portals"></ul></div><div class="card"><h2>出生点</h2><ul id="spawns"></ul><p class="note">标记反映运行时位置。进度依赖设施以实际截图和交互测试另行检查。</p></div></section>
</main><script>
const maps=__DATA__;
const names={cottage_interior:'橡树小屋室内',cottage_yard:'私人庭院',station_path:'林间小站',windmill_market:'风车集市',stream_valley:'溪流花谷',whispering_woods:'微风松林',mirror_lake:'镜湖浅滩',starlight_hill:'星光山丘',tiny_city:'晴空微缩小镇',mine:'松林矿洞',tiny_ski:'云顶滑雪场'};
const byId=id=>document.getElementById(id);let show=false;
const verification=__VERIFICATION__;if(verification.summary){byId('validation').textContent=verification.summary;let a=document.createElement('a');a.href='verification.json';a.textContent=' 查看验证记录';byId('validation').append(a)}
for(const m of maps){let o=document.createElement('option');o.value=m.scene;o.textContent=names[m.scene]||m.scene;byId('map').append(o)}
function list(id,items,format){byId(id).replaceChildren(...items.map(x=>{let li=document.createElement('li');li.textContent=format(x);return li}))}
function update(){const m=maps.find(x=>x.scene===byId('map').value);byId('old').src='before/'+m.scene+'.png';byId('new').src='after/'+m.scene+'.png';byId('detail').src='details/'+m.scene+'.png';byId('meta').textContent=m.size.join(' × ')+' 世界像素 · '+m.portals.length+' 个出口';list('portals',m.portals,x=>x.name+' → '+(names[x.target]||x.target)+' · '+(x.spawn||'默认出生点'));list('spawns',m.spawns,x=>x.name+'  ('+x.position.join(', ')+')');const svg=byId('overlay');svg.replaceChildren();svg.style.display=show?'block':'none';let z=Math.min(1200/m.size[0],660/m.size[1]);for(const [items,color] of [[m.portals,'#ffc369'],[m.spawns,'#75e4ff']])for(const x of items){let c=document.createElementNS('http://www.w3.org/2000/svg','circle');c.setAttribute('cx',640+(x.position[0]-m.size[0]/2)*z);c.setAttribute('cy',360+(x.position[1]-m.size[1]/2)*z);c.setAttribute('r',5);c.setAttribute('stroke',color);c.setAttribute('fill','#172019');c.setAttribute('stroke-width',2);svg.append(c)}}
byId('map').onchange=update;byId('split').oninput=e=>byId('new').style.clipPath='inset(0 0 0 '+e.target.value+'%)';byId('markers').onclick=()=>{show=!show;byId('markers').setAttribute('aria-pressed',String(show));update()};byId('map').value=verification.start_scene||'station_path';update();
</script></html>'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--capture-dir", type=Path, default=CAPTURE)
    capture = parser.parse_args().capture_dir.resolve()
    maps = json.loads((capture / "after/world.json").read_text(encoding="utf-8"))
    evidence = capture / "verification.json"
    verification = json.loads(evidence.read_text(encoding="utf-8")) if evidence.exists() else {}
    if verification.get("start_scene") not in {m["scene"] for m in maps}:
        verification.pop("start_scene", None)
    for group in ("before", "after", "details"):
        target = OUTPUT / group
        target.mkdir(parents=True, exist_ok=True)
        for item in maps:
            source = capture / group / (item["scene"] + ".png")
            if not source.is_file():
                raise SystemExit(f"Capture missing: {source}")
            shutil.copy2(source, target / source.name)
    (OUTPUT / "verification.json").write_text(json.dumps(verification, ensure_ascii=False, indent=2), encoding="utf-8")
    (OUTPUT / "index.html").write_text(HTML.replace("__DATA__", json.dumps(maps, ensure_ascii=True)).replace("__VERIFICATION__", json.dumps(verification, ensure_ascii=True)), encoding="utf-8", newline="\n")
    print(OUTPUT / "index.html")


if __name__ == "__main__":
    main()
