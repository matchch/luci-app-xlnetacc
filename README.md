# luci-app-xlnetacc
适用于 OpenWRT/LEDE 纯Shell实现的迅雷快鸟客户端

依赖: wget openssl-util


更新到支持快鸟新协议 300

详情见恩山论坛介绍帖 [依然是改良作品，这次的目标是 -- 迅雷快鸟](http://www.right.com.cn/forum/thread-267641-1-1.html)

## 构建

原有 IPK 工作流单独保留。`Native ImmortalWrt APK` 使用校验过的 25.12.2 SDK，直接从源文件构建 noarch APK，包含中文翻译和限定 xlnetacc 的 UCI ACL。手动运行默认只上传 Actions artifact；仅在 master 上明确勾选 publish 时创建 `apk-<版本>` Release，不覆盖旧标签。发布新内容前需递增 APK 版本。

本地：`bash tools/build-apk.sh /path/to/fresh-sdk /path/to/output`。需要全新解压的 SDK，产物包括 APK 和 SHA256SUMS。独立软件包使用 ImageBuilder 的签名索引安装；不要全局关闭签名验证。不能与同名官方包和另装的中文包混用。

# Fix
* 增加验证码获取，解决 "为了您的帐号安全，请输入图形验证码[6]" 问题，不建议开启帐号重新登录
* 适配高版本 OpenWRT
* 支持配置 ChatGPT 验证码识别（默认 OpenRouter，未配置 API Key 时使用手动输入）
* 仅模型请求使用 Wget 60 秒超时，`max_tokens` 上限为 2048。请求不指定温度或思考等级，由平台和模型使用各自的默认值。
