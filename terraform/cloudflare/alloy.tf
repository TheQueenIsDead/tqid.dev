# Alloy's UI at alloy.tqid.dev, through the tunnel and behind Access: the component graph, each
# component's health and arguments (secrets show as "(secret)"), for debugging the pipeline.
#
# Alloy runs on the host network (docker/alloy.yml), so Traefik can't route to it like the apps in
# var.subdomains. cloudflared reaches it the way it reaches sshd (ssh.tf): host.docker.internal,
# the gateway of its ssh network.
#   https://grafana.com/docs/alloy/latest/troubleshoot/debug/

resource "cloudflare_zero_trust_access_application" "alloy" {
  zone_id = data.cloudflare_zone.this.id
  name    = "alloy"
  domain  = "alloy.${data.cloudflare_zone.this.name}"
  type    = "self_hosted"
  # The UI has no login of its own, so Access is the only thing in front of it
  session_duration          = "4h"
  auto_redirect_to_identity = true
  app_launcher_visible      = true
  logo_url                  = "${local.icons}/alloy.png"
  allowed_idps              = [local.github_idp_id]
  policies = [{
    id         = cloudflare_zero_trust_access_policy.github.id
    precedence = 1
  }]
}

resource "cloudflare_dns_record" "alloy" {
  zone_id = data.cloudflare_zone.this.id
  name    = "alloy.${var.cloudflare_zone_name}"
  content = "${data.cloudflare_zero_trust_tunnel_cloudflared.nuc.id}.cfargotunnel.com"
  type    = "CNAME"
  ttl     = 1
  proxied = true
}
