# Pewma Arcade — Arquitectura Cloud en AWS (EFT)

Implementación y diseño de infraestructura en la nube de AWS para el lanzamiento oficial de **Pewma Arcade** (juego web 2048), desarrollado para el estudio independiente **Pewma Games SpA** (Valdivia, Chile).

- **Estudiante:** Victoria Gómez
- **Asignatura:** Soluciones Cloud (`006D_OLS`) — Duoc UC
- **Evaluación:** Evaluación Final Transversal (EFT)
- **Región AWS:** `us-east-1` (Norte de Virginia)
- **Prefijo de nomenclatura:** `pewma-vg-`

## Arquitectura Implementada

1. **Red y Seguridad (Parte A):**
   - **VPC:** `pewma-vg-vpc`
   - **Subredes Públicas:** `pewma-vg-vpc-subnet-public1-us-east-1a` y `pewma-vg-vpc-subnet-public2-us-east-1b`.
   - **Subredes Privadas:** `pewma-vg-vpc-subnet-private1-us-east-1a` y `pewma-vg-vpc-subnet-private2-us-east-1b`.
   - **Security Groups:** `pewma-vg-sg-alb` (HTTP 80 desde Internet), `pewma-vg-sg-app` (HTTP 80 solo desde el ALB) y `pewma-vg-sg-db` (PostgreSQL 5432 solo desde las instancias EC2).

2. **Capa de Datos y Almacenamiento (Parte B):**
   - **Amazon RDS PostgreSQL Multi-AZ (`pewma-vg-db`):** instancia `db.t3.micro` (20 GiB `gp3` cifrado) en subredes privadas (`pewma-vg-db-subnets`), sin acceso público y con respaldos automáticos de 7 días.
   - **AWS Secrets Manager:** credenciales de PostgreSQL recuperadas dinámicamente al iniciar cada instancia mediante `LabInstanceProfile`.
   - **Amazon S3 (`pewma-vg-arcade`):** bucket privado con bloqueo de acceso público y versionado habilitado.

3. **Cómputo, Balanceo y Auto Scaling (Parte C):**
   - **Launch Template (`pewma-vg-lt`):** Amazon Linux 2023 (`t3.micro`) con script automático (`user-data.sh`).
   - **Application Load Balancer (`pewma-vg-alb`) y Target Group (`pewma-vg-tg`):** distribución HTTP (`80`) y *Health Checks* en `/`.
   - **Auto Scaling Group (`pewma-vg-asg`):** mínimo 2, deseado 2 y máximo 4 instancias entre ambas zonas de disponibilidad, con escalado al 50% de CPU.

## Contenido del Repositorio

- `README.md`: documentación general de la arquitectura y listado de recursos creados.
- `user-data.sh`: script de inicialización automática ejecutado por las instancias EC2 al arrancar.
- `arquitectura-pewma-arcade.png`: diagrama completo de la solución (implementado en línea continua y diseño propuesto en línea punteada).
- `arquitectura-pewma-arcade.lucidchart`: archivo fuente editable del diagrama de arquitectura.
