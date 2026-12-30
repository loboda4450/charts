{{/*
Check for sensitive keys in .Values.config and fail if found
*/}}
{{- define "navidrome.validateSensitiveConfig" -}}
  {{- $sensitiveKeys := list "LastFM.ApiKey" "LastFM.Secret" "Prometheus.Password" -}}
  {{- range $key := $sensitiveKeys -}}
    {{- if hasKey $.Values.config $key -}}
      {{- fail (printf "\n\nThe key '%s' was found in Values.config.\nPlease remove it and use a dedicated Secret to store this sensitive data." $key) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{/*
Check for keys with ND_ prefix in .Values.config and fail if found
*/}}
{{- define "navidrome.validateNDConfig" -}}
  {{- range $key, $_ := $.Values.config -}}
    {{- if hasPrefix "ND_" $key -}}
      {{- fail (printf "\n\nThe key '%s' was found in Values.config.\nPlease use config-file keys instead of environment variables." $key) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{/*
Validates plugin items and renders them as a flat list of "url name sha256" args for the init container
*/}}
{{- define "navidrome.pluginArgs" -}}
  {{- $args := list -}}
  {{- range $i, $item := .Values.plugins.items -}}
    {{- $url := required (printf "plugins.items[%d].url is required" $i) $item.url -}}
    {{- $name := $item.name | default (base (urlParse $url).path) -}}
    {{- if not (regexMatch "^[A-Za-z0-9._-]+\\.ndp$" $name) -}}
      {{- fail (printf "plugins.items[%d]: name '%s' must be a plain file name ending with .ndp" $i $name) -}}
    {{- end -}}
    {{- $sha := $item.sha256 | default "" -}}
    {{- if and $sha (not (regexMatch "^[A-Fa-f0-9]{64}$" $sha)) -}}
      {{- fail (printf "plugins.items[%d]: sha256 must be a 64 character hex string" $i) -}}
    {{- end -}}
    {{- $args = concat $args (list $url $name $sha) -}}
  {{- end -}}
  {{- toJson $args -}}
{{- end -}}

{{/*
Validates that only one secret method is used for a given service.
Usage: {{ include "mychart.validateSecret" (dict "context" . "service" .Values.secret.spotify "name" "Spotify") }}
*/}}
{{- define "navidrome.validateSecret" -}}
  {{- if .service -}}
    {{- if and .service.existing_secret (or .service.id .service.secret .service.api_key) -}}
      {{- fail (printf "%s: Cannot provide manual credentials (id/secret/api_key) when 'existing_secret' is set." .name) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}