# Cartography & Map Making Route Planner (ARA 3690) - plans a route over map sheets from your own distance and pace: moving time, stops and overall pace (no external map or navigation)
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:36900.
require "http/server"
require "json"

module Ara3690
  VERSION         = "0.1.0"
  PORT            = 36900
  NAME_EN         = "Cartography & Map Making Route Planner"
  NAME_PT         = "Cartografia e desenho de mapas · Planejador de rota"
  NAME_ES         = "Cartografía y dibujo de mapas · Planificador de ruta"
  DEFAULTS        = [20.0, 4.0, 3.0, 10.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure calculation core. Inputs a..d and a mode/variant index (0..4);
  # returns the four headline figures shown in the UI, CLI and API.
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    moving = b > 0 ? a / b * f : 0.0
    stops = c * d / 60.0
    total = moving + stops
    [total, moving, stops, a > 0 ? total * 60.0 / a : 0.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara3690"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the headline figure across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[0] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#e2e8f0"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 3690 - headline figure by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Cartography & Map Making Route Planner · ARA 3690</title><style>
:root{--acc:#e2e8f0;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#e2e8f033,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:grid;grid-template-columns:1.2fr .8fr;gap:18px}header{grid-column:1/-1}.stats{grid-template-columns:1fr 1fr}@media(max-width:760px){.wrap{grid-template-columns:1fr}}
</style></head><body><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="map"><path d="M14 28 L44 16 L76 28 L106 16 V92 L76 104 L44 92 L14 104Z" fill="none" stroke="#e2e8f0" stroke-width="8" stroke-linejoin="round"/><path d="M44 16 V92 M76 28 V104" stroke="#e2e8f0" stroke-width="5" opacity=".7"/></svg></div><span class="pill">ARA 3690 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<section class="panel"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="20.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="4.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="3.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="10.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</div><footer>ARA 3690 · Cartography & Map Making · 127.0.0.1:36900</footer>
<script>
var I18N={"en": {"tag": "plans a route over map sheets from your own distance and pace: moving time, stops and overall pace (no external map or navigation)", "calc": "Calculate", "variant": "Mode / variant", "result": "Result", "notes": "Map notes", "local": "Local-first · no account · nothing leaves this machine", "api": "API on this port", "demo": "Deterministic demo", "name": "Cartography & Map Making Route Planner", "in0": "Distance (km, your number)", "out0": "Total time (hours)", "in1": "Moving speed (km/h)", "out1": "Moving time (hours)", "in2": "Stops", "out2": "Stop time (hours)", "in3": "Minutes per stop", "out3": "Overall pace (min/km)", "var0": "Easy ground", "var1": "Standard", "var2": "Rolling ground", "var3": "Steep / rough", "var4": "Light & downhill", "note0": "Distance and pace are your numbers: this tool does the arithmetic, it does not fetch a map.", "note1": "Stops are part of the route, not a failure of it; budget them honestly.", "note2": "Overall pace (with stops) is the number to tell whoever waits for you.", "note3": "Rough ground multiplies moving time; pick the terrain variant before trusting the total."}, "pt": {"tag": "planeja uma rota em folhas de mapa a partir da sua distância e ritmo: tempo em movimento, paradas e ritmo geral (sem mapa externo nem navegação)", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de mapa", "local": "Local e privado · sem conta · nada sai desta máquina", "api": "API nesta porta", "demo": "Demo determinística", "name": "Cartografia e desenho de mapas · Planejador de rota", "in0": "Distância (km, seu número)", "out0": "Tempo total (horas)", "in1": "Velocidade em movimento (km/h)", "out1": "Tempo em movimento (horas)", "in2": "Paradas", "out2": "Tempo parado (horas)", "in3": "Minutos por parada", "out3": "Ritmo geral (min/km)", "var0": "Terreno fácil", "var1": "Padrão", "var2": "Terreno ondulado", "var3": "Íngreme / áspero", "var4": "Leve e descida", "note0": "Distância e ritmo são seus números: a ferramenta faz a conta, não busca mapa.", "note1": "Paradas fazem parte da rota, não são falha dela; orce-as com honestidade.", "note2": "O ritmo geral (com paradas) é o número para dizer a quem espera você.", "note3": "Terreno áspero multiplica o tempo em movimento; escolha a variante antes de confiar no total."}, "es": {"tag": "planifica una ruta en hojas de mapa desde tu distancia y ritmo: tiempo en movimiento, paradas y ritmo general (sin mapa externo ni navegación)", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de mapa", "local": "Local y privado · sin cuenta · nada sale de esta máquina", "api": "API en este puerto", "demo": "Demo determinista", "name": "Cartografía y dibujo de mapas · Planificador de ruta", "in0": "Distancia (km, tu número)", "out0": "Tiempo total (horas)", "in1": "Velocidad en movimiento (km/h)", "out1": "Tiempo en movimiento (horas)", "in2": "Paradas", "out2": "Tiempo detenido (horas)", "in3": "Minutos por parada", "out3": "Ritmo general (min/km)", "var0": "Terreno fácil", "var1": "Estándar", "var2": "Terreno ondulado", "var3": "Empinado / áspero", "var4": "Ligero y bajada", "note0": "La distancia y el ritmo son tus números: la herramienta calcula, no busca un mapa.", "note1": "Las paradas son parte de la ruta, no un fallo; presupuéstalas con honestidad.", "note2": "El ritmo general (con paradas) es el número para decir a quien te espera.", "note3": "El terreno áspero multiplica el tiempo en movimiento; elige la variante antes de confiar en el total."}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var mv=b?a/b*f:0,st=c*d/60,tot=mv+st;return[tot,mv,st,a?tot*60/a:0];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara3690-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
var saved='en';try{saved=localStorage.getItem('ara3690-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara3690","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.status_code = 404
        ctx.response.print "not found"
      end
    end
    puts "ARA 3690 Cartography & Map Making Route Planner at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara3690 #{VERSION}"
    else
      puts "usage: ara3690 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
