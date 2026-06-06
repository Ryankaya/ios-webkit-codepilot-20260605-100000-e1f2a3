import Foundation

struct Snippet: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var code: String
    var language: Language
    var createdAt: Date = Date()
    var isFavorite: Bool = false
    var tags: [String] = []

    enum Language: String, CaseIterable, Codable {
        case javascript = "JavaScript"
        case html = "HTML"

        var icon: String {
            switch self {
            case .javascript: return "curlybraces"
            case .html: return "globe"
            }
        }

        var accentColor: String {
            switch self {
            case .javascript: return "yellow"
            case .html: return "orange"
            }
        }
    }

    static let builtIn: [Snippet] = [
        Snippet(
            title: "Fibonacci",
            code: """
function fib(n) {
  if (n <= 1) return n;
  return fib(n - 1) + fib(n - 2);
}

for (let i = 0; i <= 15; i++) {
  console.log(`fib(${i}) = ${fib(i)}`);
}
""",
            language: .javascript,
            tags: ["algorithm", "recursion"]
        ),
        Snippet(
            title: "Bubble Sort",
            code: """
function bubbleSort(arr) {
  const a = [...arr];
  for (let i = 0; i < a.length; i++) {
    for (let j = 0; j < a.length - i - 1; j++) {
      if (a[j] > a[j + 1]) [a[j], a[j+1]] = [a[j+1], a[j]];
    }
  }
  return a;
}

const nums = [64, 34, 25, 12, 22, 11, 90];
console.log("Before:", JSON.stringify(nums));
console.log("After:", JSON.stringify(bubbleSort(nums)));
""",
            language: .javascript,
            tags: ["algorithm", "sorting"]
        ),
        Snippet(
            title: "Fetch & Parse JSON",
            code: """
async function fetchUsers() {
  const res = await fetch('https://jsonplaceholder.typicode.com/users');
  const users = await res.json();
  users.slice(0, 3).forEach(u => {
    console.log(`${u.name} <${u.email}> — ${u.company.name}`);
  });
}

fetchUsers();
""",
            language: .javascript,
            tags: ["network", "async", "json"]
        ),
        Snippet(
            title: "Canvas Animation",
            code: """
<!DOCTYPE html>
<html>
<body style="margin:0;background:#0f0f1a">
<canvas id="c" width="400" height="700"></canvas>
<script>
const canvas = document.getElementById('c');
const ctx = canvas.getContext('2d');
const particles = Array.from({length:120}, () => ({
  x: Math.random()*400, y: Math.random()*700,
  r: Math.random()*2+0.5,
  vx: (Math.random()-0.5)*0.5, vy: (Math.random()-0.5)*0.5,
  hue: Math.random()*360
}));
function draw() {
  ctx.fillStyle='rgba(15,15,26,0.15)';
  ctx.fillRect(0,0,400,700);
  particles.forEach(p => {
    p.x+=p.vx; p.y+=p.vy;
    if(p.x<0||p.x>400) p.vx*=-1;
    if(p.y<0||p.y>700) p.vy*=-1;
    ctx.beginPath();
    ctx.arc(p.x,p.y,p.r,0,Math.PI*2);
    ctx.fillStyle=`hsl(${p.hue},80%,70%)`;
    ctx.fill();
  });
  requestAnimationFrame(draw);
}
draw();
</script>
</body>
</html>
""",
            language: .html,
            tags: ["canvas", "animation"]
        ),
        Snippet(
            title: "Prime Sieve",
            code: """
function sieve(limit) {
  const composite = new Array(limit + 1).fill(false);
  composite[0] = composite[1] = true;
  for (let i = 2; i * i <= limit; i++) {
    if (!composite[i]) {
      for (let j = i * i; j <= limit; j += i) composite[j] = true;
    }
  }
  return Array.from({length: limit - 1}, (_, i) => i + 2)
              .filter(n => !composite[n]);
}

const primes = sieve(100);
console.log(`Primes up to 100 (${primes.length} total):`);
console.log(primes.join(', '));
""",
            language: .javascript,
            tags: ["math", "algorithm"]
        ),
        Snippet(
            title: "Promise Chain",
            code: """
function delay(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

async function pipeline() {
  console.log("Step 1: starting");
  await delay(100);
  console.log("Step 2: processing");
  await delay(100);
  const result = await Promise.all([
    Promise.resolve(42),
    Promise.resolve("hello"),
    delay(50).then(() => [1, 2, 3])
  ]);
  console.log("Step 3: results:", JSON.stringify(result));
  return result;
}

pipeline().then(r => console.log("Done:", JSON.stringify(r)));
""",
            language: .javascript,
            tags: ["async", "promise"]
        ),
        Snippet(
            title: "Interactive CSS Card",
            code: """
<!DOCTYPE html>
<html>
<head>
<style>
  body { background:#1a1a2e; display:flex; justify-content:center;
         align-items:center; height:100vh; margin:0; font-family:system-ui; }
  .card { width:280px; padding:24px; border-radius:20px;
          background:linear-gradient(135deg,#667eea,#764ba2);
          box-shadow:0 20px 60px rgba(102,126,234,.4);
          color:white; cursor:pointer; transition:transform .2s,box-shadow .2s; }
  .card:hover { transform:translateY(-6px) scale(1.02);
                box-shadow:0 30px 80px rgba(102,126,234,.6); }
  .card h2 { margin:0 0 8px; font-size:1.4em; }
  .card p { margin:0; opacity:.85; font-size:.95em; line-height:1.5; }
  .tag { display:inline-block; margin-top:16px; padding:4px 12px;
         background:rgba(255,255,255,.2); border-radius:20px; font-size:.8em; }
</style>
</head>
<body>
<div class="card" onclick="this.style.background=
  `linear-gradient(135deg,hsl(${Math.random()*360},70%,50%),hsl(${Math.random()*360},70%,40%))`">
  <h2>✦ CodePilot Card</h2>
  <p>Tap me to randomise the gradient. WebKit renders full CSS and JavaScript.</p>
  <span class="tag">webkit</span>
</div>
</body>
</html>
""",
            language: .html,
            tags: ["css", "animation", "interactive"]
        )
    ]
}
