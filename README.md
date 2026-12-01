# MQTT Local Lab

A disposable Eclipse Mosquitto broker for experimenting with MQTT 3.1.1 and MQTT 5.
Requires Docker Engine and Docker Compose v2 with `up --wait` support.
The broker image is pinned to `eclipse-mosquitto:2.0.23` from the
[official image](https://hub.docker.com/_/eclipse-mosquitto).

```bash
docker compose up -d --wait --wait-timeout 45
sh scripts/smoke.sh
```

The smoke test publishes a retained QoS 1 message to a unique topic, subscribes,
checks the received payload and clears the retained message. A failed test exits
nonzero. The broker remains running so you can explore it.

## Try publish / subscribe

In one terminal:

```bash
docker compose exec broker mosquitto_sub -h localhost -t 'lab/#' -v
```

In another:

```bash
docker compose exec broker mosquitto_pub -h localhost -t lab/hello -m 'Hello MQTT' -q 1
```

For MQTT 5, add `-V mqttv5` to both client commands. Host clients can connect to
`localhost:1883`, including the companion
[telemetry simulator](https://github.com/MQTTLibs/mqtt-telemetry-simulator).

```bash
docker compose logs --tail 50 broker
docker compose down
```

Messages and retained state are held in memory and discarded when the broker is
restarted. No persistent data volume or credentials are created. Port 1883 is
published on IPv4 loopback only. Anonymous access is intentional for this local
lab; other containers on the Compose network can also reach the broker. This
configuration is for local development. Use authentication, ACLs and TLS for a
deployment that needs remote access. If port 1883 is busy, change the host side to
`127.0.0.1:1884:1883` and use port 1884 in host clients.

## Türkçe

Docker Compose ile yerel MQTT deneme ortamı. `sh scripts/smoke.sh` gerçek bir
yayın/abonelik turunu doğrular. `docker compose down` ortamı kapatır; broker
yeniden başladığında bellekteki mesajlar silinir. MIT lisanslıdır.
