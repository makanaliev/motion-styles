<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><title>{{TITLE}}</title>
<script src="assets/gsap.min.js"></script>
<style>
@font-face{font-family:'Onest';src:url('assets/fonts/Onest.ttf') format('truetype');font-weight:100 900}
@font-face{font-family:'AnastasiaScript';src:url('assets/fonts-local/AnastasiaScript.ttf') format('truetype')}
@font-face{font-family:'Caveat';src:url('assets/fonts/Caveat.ttf') format('truetype')}
*{box-sizing:border-box}
html,body{margin:0;width:1080px;height:1920px;overflow:hidden;background:#fbfaf7}
#main{position:relative;width:1080px;height:1920px;overflow:hidden;background:#fbfaf7;font-family:Onest,sans-serif;color:#1d1a17}
img{-webkit-user-drag:none}
</style></head><body>
<div id="main" data-composition-id="main" data-start="0" data-duration="{{END}}" data-width="1080" data-height="1920" data-fps="60">
<div id="sc" class="clip" data-start="0" data-duration="{{END}}" data-track-index="1" style="position:absolute;inset:0"></div>
{{AUDIO}}
</div>
<script>{{DATA}}</script>
<script>{{CLAWD}}</script>
<script>{{PIXEL}}</script>
<script>{{SCENES}}</script>
</body></html>
