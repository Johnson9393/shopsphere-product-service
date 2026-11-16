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
{{- end }}
