#!/bin/bash

# 1. Apache, el cliente de PostgreSQL y jq
dnf install -y httpd postgresql17 jq
systemctl enable --now httpd

# 2. El juego, copiado desde el bucket privado
aws s3 sync s3://pewma-vg-arcade /var/www/html

# 3. La zona de disponibilidad de esta instancia
ZONA=$(ec2-metadata --availability-zone | cut -d " " -f 2)

# 4. La contraseña de la base, leída desde Secrets Manager
export PGPASSWORD=$(aws secretsmanager get-secret-value --region us-east-1 \
 --secret-id 'arn:aws:secretsmanager:us-east-1:456899762437:secret:rds!db-724a0c54-826b-47fc-8318-999b3fbd30e9-yNHf3v' \
 --query SecretString --output text | jq -r .password)

# 5. El registro de esta instancia en la base
export PGHOST=pewma-vg-db.czpkjuenjp3x.us-east-1.rds.amazonaws.com
export PGUSER=postgres PGDATABASE=postgres
psql -c "CREATE TABLE IF NOT EXISTS servidores \
 (nombre text, zona text, arranque timestamptz DEFAULT now())"
psql -c "INSERT INTO servidores (nombre, zona) VALUES ('$(hostname)', '$ZONA')"
REGISTRO=$(psql -At -c "SELECT string_agg(nombre || ' (' || zona || ')', ', ' \
 ORDER BY arranque) FROM servidores")

# 6. El pie de página, con tus iniciales
echo "<p>Pewma Arcade · VG · Servido por: $(hostname) ($ZONA) · \
Registro en la base: $REGISTRO</p>" >> /var/www/html/index.html
