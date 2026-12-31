"""Create an offline screening page with no external requests, including the video."""
import base64
from pathlib import Path
root=Path(__file__).resolve().parents[1]
out=root.parent
def inline(src,mime):
    return "data:"+mime+";base64,"+base64.b64encode(src.read_bytes()).decode('ascii')
s=(root/"index.html").read_text().split("<main>")[0]
s=s.replace("url(assets/fonts/Inter.ttf)","url("+inline(root/'assets/fonts/Inter.ttf','font/ttf')+")").replace("url(assets/fonts/Fraunces.ttf)","url("+inline(root/'assets/fonts/Fraunces.ttf','font/ttf')+")")
s+="""
<style>
header{padding-bottom:clamp(1rem,3vw,2rem)}
header span{font-size:.88rem}
#links{display:flex;align-items:center;gap:18px;flex-wrap:wrap}
video{width:min(100%,131vh);height:auto;aspect-ratio:16/9}
@media(max-width:600px){header span{display:none}}
</style>
<main>
<header><div class="word"><img src="MARK" alt=""><h1>IRL Sidequest</h1></div><span>Launch film · 64 seconds</span></header>
<video playsinline controls preload="metadata" aria-label="Sundae on a Tuesday" width="1280" poster="POSTER" src="MOVIE"><track kind="captions" srclang="en" label="English" src="CAPS"></video>
<footer><div><h2>Sundae on a Tuesday</h2><small>64 seconds · Stereo · English captions</small></div>
<div id="links"><a id="get" download="Sidequest-film.mp4" href="#">Save film</a></div></footer>
</main><script>
const film=document.querySelector("video");
document.querySelector("#get").href=film.src;
if(location.protocol.startsWith("http")){
 const link=document.createElement("a");link.href="/film/";link.textContent="All four cuts";document.querySelector("#links").prepend(link);
}
</script></html>"""
s=s.replace("MARK",inline(root/'assets/art/mark.png','image/png')).replace('POSTER',inline(root/'poster.jpg','image/jpeg')).replace('CAPS',inline(root/'captions/film.vtt','text/vtt')).replace('MOVIE',inline(out/'Sidequest-film.mp4','video/mp4'))
(out/'Sidequest-watch.html').write_text(s)
