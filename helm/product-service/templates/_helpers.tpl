{{- define "app.name" -}}
{{- .Chart.Name }}
{{- end }}

{{- define "app.runtimeEnv" -}}
- name: SERVER_PORT
  value: "8001"
- name: AWS_REGION
  value: {{ .Values.awsRegion | default "us-east-1" | quote }}
- name: DB_HOST
  valueFrom:
    secretKeyRef:
      name: product-db
      key: host
- name: DB_PORT
  valueFrom:
    secretKeyRef:
      name: product-db
      key: port
- name: DB_USER
  valueFrom:
    secretKeyRef:
      name: product-db
      key: username
- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: product-db
      key: password
- name: DB_NAME
  valueFrom:
    secretKeyRef:
      name: product-db
      key: dbname

- name: OTEL_SERVICE_NAME
  value: {{ .Chart.Name | quote }}
- name: OTEL_EXPORTER_OTLP_ENDPOINT
  value: http://adot-collector.kube-system.svc.cluster.local:4318
- name: OTEL_EXPORTER_OTLP_PROTOCOL
  value: http/protobuf
- name: OTEL_TRACES_EXPORTER
  value: otlp
- name: OTEL_METRICS_EXPORTER
  value: none
- name: OTEL_LOGS_EXPORTER
  value: none
- name: OTEL_PROPAGATORS
  value: tracecontext,baggage

{{- end }}
