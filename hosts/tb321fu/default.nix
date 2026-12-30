# TB321FU 平板 host（dinit）。
{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/default.nix
    ./apps
    ./desktop
    ./hardware
    ./system
  ];

  networking.hostName = "tb321fu";

  # DeepSeek Harness 网页 UI，服务定义在根模块 services/dsh。
  # 代理面板：mihomo 自带把 zashboard 挂在 http://127.0.0.1:9090/ui/
  services.mihomo.webui = pkgs.zashboard;

  # mihomo 的 tun.auto-redirect 启动时抓本机地址做排除集合；若早于 wlan0 拿到
  # IP 启动，入站 TCP（SSH）会被重定向到 auto-redirect 端口，表现为 22 超时。
  # 等默认路由出现后再启动 mihomo。
  dinit.services.mihomo.command = lib.mkForce (toString (pkgs.writeShellScript "mihomo-start" ''
    i=0
    while [ "$i" -lt 120 ]; do
      if ${pkgs.iproute2}/bin/ip -4 route show default | ${pkgs.gnugrep}/bin/grep -q .; then
        break
      fi
      ${pkgs.coreutils}/bin/sleep 1
      i=$((i + 1))
    done
    exec ${pkgs.mihomo}/bin/mihomo -d /var/lib/private/mihomo \
      -f /run/agenix/mihomo-config -ext-ui ${pkgs.zashboard}
  ''));

  services.dsh-web = {
    enable = true;
    dinit-health.enable = true;
    package = pkgs.dsh-web;
    profile = "nix-web";
    environment = lib.optionalAttrs (config.networking.proxy.default != null) {
      HTTP_PROXY = config.networking.proxy.default;
      HTTPS_PROXY = config.networking.proxy.default;
    };
  };

  dinit.cgroups."system/dsh-web" = {
    memoryMax = "4G";
    memoryHigh = "3G";
    pidsMax = 2048;
    oomGroup = true;
  };
  dinit.services.dsh-web."run-in-cgroup" = "/system/dsh-web";
}
