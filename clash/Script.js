// Define main function (script entry)
//
// ⚠️ 这是 **全局扩展脚本**（Profiles 里的 Script），对所有订阅都生效：
//    订阅的组名可能不同（BV 是 ♻️自动选择，一元机场是 自动选择），所以下面的
//    规则/组名全部动态解析；找不到目标组就跳过该条规则，绝不硬编码。
//    原因：规则引用不存在的组会让 mihomo 校验失败，整份配置起不来
//    （一元机场没有 ♻️自动选择，2026-12-11 用 `verge-mihomo -t` 实测报
//     `proxy [♻️自动选择] not found`）。
//
// 1) opencode.ai 走 dshd 专用的「⚡DSH自动」组，不要落到兜底 MATCH 规则里
//    手工选中的单个节点。
//
// 原因（2026-10-01 排查）：opencode.ai 没有专门规则 → 落到 MATCH → BV用户后台! 组。
// 该组手工选中台湾节点时会 stall，mihomo 日志报
//   [TCP] ...(node) --> opencode.ai:443 error: timeout: no recent network activity
// 隧道断开后 dsh 的 OpenAI/Anthropic SDK 就报 "Connection error."（TRANSPORT）。
// 2026-10-01 先把它改到 ♻️自动选择；2026-12-11 再升级为专用组，原因见第 6 节。
//
// ⚠️ 不要改成 DIRECT：GPT/Grok 系模型在 OpenCode Go 上要求非大陆出口，
//    实测 DIRECT 会返回 403 unsupported_country_region_territory。
//
// 2) www.bing.com / r.bing.com 提到最前面走 DIRECT
//
// 原因（2026-11-09 排查）：订阅自带的 `DOMAIN,www.bing.com,🔥ChatGPT` 让 Bing
// 走代理节点，实测搜索 12.0s、联想接口 www.bing.com/osjson.aspx 4.5s；
// 同样请求直连只要 0.4～0.5s，而 cn.bing.com 本来就有 DIRECT 规则（0.4s）。
// www.bing.com 本身会 302 跳到 cn.bing.com，走代理纯属绕远路。
// 注意只放行 www/r，Copilot 依赖的 sydney.bing.com、edgeservices.bing.com、
// bingviz、bingapis 保持走代理不动。
//
// 注意：本机 Clash Verge（2.5.x）**不支持 merge profile 的 prepend-rules**
// （写了会被当未知键原样塞进生成的配置，mihomo 直接忽略）；支持的是
// 这个 Script profile，所以在 main() 里改 config.rules / config['proxy-groups']。

function main(config, profileName) {
  config.rules = config.rules || [];
  const groups = config['proxy-groups'] || (config['proxy-groups'] = []);
  const proxies = config.proxies || [];

  // 6) dshd（DSH Desktop）专用自动组
  //
  // 现象（2026-12-11 排查）：dshd 跑任务时偶发 "Connection error."（TRANSPORT）
  // 和 "Request timed out."，重试 3～5 次仍失败。
  //
  // 排查结果：dsh 的 opencode-go 请求 → opencode.ai → ♻️自动选择（url-test）。
  //   - 订阅给该组 interval=1800s（30 分钟）、tolerance=0：节点中途 stall 后
  //     最长要等 30 分钟才会被判定挂掉，而 dsh 自带的重试是秒级的，
  //     全部重试都打在同一个坏节点上；
  //   - 候选节点里一半是 hy2(UDP)，url-test 只按延迟挑最快的，经常选中 hy2；
  //     hy2 在丢包/限速时会静默 stall（TCP 没断，健康检查之外看不出来）。
  //
  // 处理：
  //   - 自动组 检查周期缩到 300s、tolerance 100ms（GitHub / Yandex 一起受益）；
  //   - 新建 ⚡DSH自动：只保留 AnyTLS（TLS/TCP）节点、健康检查直接打
  //     opencode.ai、interval 30s、tolerance 150ms（延迟相近时不来回切节点，
  //     避免打断长连接）；订阅没有 AnyTLS 节点时退回用整份列表，组不会为空；
  //     30s 是按 dsh 重试窗口倒推的：5 次重试（0.5→8s 退避）约 35s，
  //     检查周期必须小于它，否则节点挂了也来不及在重试期间切走；
  //   - opencode.ai 规则改指该组；建不出组时退回自动组，再没有就不加规则。
  //   - 节点列表每次从订阅的自动组动态取，机场改名/换节点不用手改这里。
  const AUTO_NAMES = ['♻️自动选择', '自动选择'];
  const auto = AUTO_NAMES
    .map(n => groups.find(g => g.name === n && g.type === 'url-test'))
    .find(Boolean) || groups.find(g => g.type === 'url-test');

  const DSH_GROUP = '⚡DSH自动';
  let dsh = groups.find(g => g.name === DSH_GROUP) || null;

  if (auto) {
    auto.interval = 300;
    auto.tolerance = 100;

    if (!dsh) {
      const nodes = auto.proxies || [];
      const typeOf = new Map(proxies.map(p => [p.name, p.type]));
      const tcpNodes = nodes.filter(n => /\(AnyTLS\)$/.test(n) || typeOf.get(n) === 'anytls');
      const picked = tcpNodes.length ? tcpNodes : nodes;
      if (picked.length) {
        dsh = {
          name: DSH_GROUP,
          type: 'url-test',
          url: 'https://opencode.ai/',
          interval: 30,
          tolerance: 150,
          timeout: 5000,
          lazy: false,
          proxies: picked.slice(),
        };
        groups.push(dsh);
      }
    }
  }

  const autoTarget = auto ? auto.name : null;
  const opencodeTarget = dsh ? DSH_GROUP : autoTarget;

  // 目标都来自上面找到/创建的组，DIRECT 永远存在，不会产生悬空引用
  const addRules = rules => {
    for (const r of rules) {
      if (!config.rules.includes(r)) config.rules.unshift(r);
    }
  };

  // 2) Bing 直连
  addRules(['DOMAIN,r.bing.com,DIRECT', 'DOMAIN,www.bing.com,DIRECT']);

  // 3) 翻译相关（2026-11-24）：微软翻译接口走代理会被 reset（直连 453ms 返回），
  //    Brave 自带翻译的 widget 走代理 6.8s、直连 2.1s。
  addRules(['DOMAIN,edge.microsoft.com,DIRECT']);
  if (autoTarget) addRules([`DOMAIN,translate.brave.com,${autoTarget}`]);

  // 4) GitHub / OpenCode 使用自动测速组，避免固定节点偶发失效。
  //    实测：GitHub 直连会超时，原 BV用户后台! 固定节点偶发失败；
  //    自动测速组对两站点均能返回，适合 Clash 长期开启。
  //    opencode.ai 优先走 ⚡DSH自动（更短的健康检查周期、排除 hy2）。
  if (autoTarget) {
    addRules([
      `DOMAIN-SUFFIX,github.com,${autoTarget}`,
      `DOMAIN-SUFFIX,opencode.ai,${opencodeTarget}`,
    ]);
  }

  // 5) Yandex 及其静态资源、登录/跳转域名统一走代理。
  //    2026-12-07 实测：yandex.com / yandex.ru 直连失败或触发验证码，
  //    通过 Clash 访问 yandex.com 正常；只加主域名会漏掉 yastatic.net 等资源。
  if (autoTarget) {
    addRules([
      'DOMAIN-SUFFIX,yandex.com',
      'DOMAIN-SUFFIX,yandex.ru',
      'DOMAIN-SUFFIX,yandex.net',
      'DOMAIN-SUFFIX,yastatic.net',
      'DOMAIN-SUFFIX,ya.ru',
      'DOMAIN-SUFFIX,dzen.ru',
    ].map(r => `${r},${autoTarget}`));
  }

  return config;
}
