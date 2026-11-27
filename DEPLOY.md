# 夜 vault Cloud 部署步骤

推荐组合：Cloudflare Pages（托管前端、提供 HTTPS） + Supabase（账户、Postgres、Realtime）。不需要自有域名即可获得 `*.pages.dev` 地址。

## 1. 创建 Supabase 项目
1. 打开 https://supabase.com 并注册/登录。
2. 创建一个新 project，保存好数据库项目密码（不要填进网页）。
3. 进入 SQL Editor，打开项目中的 `schema.sql`，完整执行。
4. 进入 Project Settings / API（或 Connect 页面），复制 Project URL 和 publishable key；旧项目可能显示 anon key。**绝不要复制 service_role/secret key 到前端。**
5. 进入 Database / Replication（界面名称可能变化），确认 `public.vaults` 已启用 Realtime/加入 `supabase_realtime` publication。

## 2. 创建唯一账户
1. 先在 Supabase Authentication 的 Users 页面创建用户，或临时允许注册并通过本应用“首次创建账户”创建你自己的邮箱账户。
2. 如果邮箱确认已开启，先完成邮件确认。
3. 成功登录后，立刻到 Authentication > Settings / Sign In settings，关闭 “Allow new users to sign up” / 新用户注册。保留现有用户登录。
4. 开启可用的 MFA；账户登录密码不要与保险库解密口令相同。

说明：RLS 默认只允许已登录用户访问其 `user_id` 对应的单行数据。关闭公开注册是额外的单人账户控制；若你日后要创建第二个账户，需重新开放注册并再次关闭。

## 3. 部署前端到 Cloudflare Pages
最简单方法：
1. 在 https://github.com 新建一个**私有**仓库（避免把自己的配置或备份公开）。
2. 将 `index.html` 上传到仓库根目录；也可将整个项目上传。
3. 登录 https://dash.cloudflare.com，进入 Workers & Pages > Create > Pages > Connect to Git。
4. 选择仓库；Framework preset 选 None，Build command 留空或填 `exit 0`，Build output directory 填 `/` 或仓库根目录（按界面要求选择）。
5. 完成部署后会得到 `https://项目名.pages.dev`。Cloudflare Pages 为该地址提供 HTTPS。
6. 用该网址在电脑和手机浏览器打开应用。

官方静态 HTML 部署说明：https://developers.cloudflare.com/pages/framework-guides/deploy-anything/

## 4. 首次连接应用
1. 打开 Pages 网址，在连接页填写 Supabase Project URL 和 publishable/anon key，点“连接服务”。
2. 创建/登录你的账户。
3. 输入独立的保险库解密口令。第一次解锁会创建加密保险库；在另一台设备打开同一网址，连接相同 Supabase 项目并登录同一账户，再输入同一解密口令即可同步。
4. 用“导出加密备份”下载 JSON。请存放在加密磁盘或离线安全位置，不要公开分享。

## 5. 上线前安全检查
- Supabase `vaults` 表已启用 RLS，四条策略都限制 `auth.uid() = user_id`。
- 关闭公开注册；开启 MFA（若可用）；账户使用强且独立的登录密码。
- 仅使用 publishable/anon key；service_role/secret key 永远不能进入 HTML、Git 或浏览器。
- 先用测试资料验证：服务器数据库中的 `payload` 应是随机密文，不是明文标题或密码。
- 备份恢复先用无关紧要的测试内容验证。
- 保险库解密口令遗失无法找回；离线保存。
- 免费 Supabase 项目可能在 1 周不活动后暂停，免费计划不含自动数据库备份。对重要资料要定期手动导出加密备份；需要更可靠可用性和托管备份时，评估付费方案。
- 当前原型不应被视为已审计的商业密码管理器。重要密码建议先用成熟密码管理器，或在投入生产前安排独立安全审查。
