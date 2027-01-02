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
Validates plugin items (a map of file name => settings) and renders them as a flat JSON list of
"url name sha256" args for the init container. Entries with `enabled: false` are skipped.
*/}}
{{- define "navidrome.pluginArgs" -}}
  {{- $args := list -}}
  {{- range $name, $item := (.Values.plugins.items | default dict) -}}
    {{- if ne (toString (dig "enabled" true $item)) "false" -}}
      {{- if not (regexMatch "^[A-Za-z0-9._-]+\\.ndp$" $name) -}}
        {{- fail (printf "plugins.items key '%s' must be a plain file name ending with .ndp" $name) -}}
      {{- end -}}
      {{- $url := required (printf "plugins.items.%s.url is required" $name) $item.url -}}
      {{- $sha := $item.sha256 | default "" -}}
      {{- if and $sha (not (regexMatch "^[A-Fa-f0-9]{64}$" $sha)) -}}
        {{- fail (printf "plugins.items.%s.sha256 must be a 64 character hex string" $name) -}}
      {{- end -}}
      {{- $args = concat $args (list $url $name $sha) -}}
    {{- end -}}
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