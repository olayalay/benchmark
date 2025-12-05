# 📊 Guide d'Accès à Grafana - Visualisation des Données

## 🔐 Connexion à Grafana

1. **Ouvrir Grafana** : http://localhost:3001
2. **Identifiants** :
   - Username: `admin`
   - Password: `admin`
3. Au premier login, vous pouvez changer le mot de passe ou cliquer sur "Skip"

## 📈 Dashboards Disponibles

### 1. JVM Dashboard (Métriques Java)
**Chemin** : Dashboards → Browse → JVM Metrics

**Métriques affichées** :
- **Memory Usage** : Heap utilisé/max, Non-Heap, GC Rate
- **Threads** : Total threads, Daemon threads, Peak threads
- **CPU Usage** : Process CPU vs System CPU
- **HikariCP** : Connexions actives/idle, temps d'attente
- **GC Activity** : Nombre de collections, temps passé en GC

**Services monitorés** :
- Jersey (service-jersey)
- Spring MVC (service-springmvc)
- Spring Data REST (service-springdata)

### 2. JMeter Dashboard (Métriques de Performance)
**Chemin** : Dashboards → Browse → JMeter Metrics

**Métriques affichées** :
- **Throughput** : Requêtes/seconde par service
- **Latency** : p50, p95, p99 percentiles
- **Error Rate** : Taux d'erreur par endpoint
- **Active Users** : Threads actifs dans le temps

**Note** : Ce dashboard nécessite l'exécution de tests JMeter avec le Backend Listener InfluxDB configuré.

## 🔍 Vérification des Data Sources

### Prometheus (Déjà configuré)
1. Aller dans **Configuration** → **Data Sources**
2. Vérifier que **Prometheus** est présent et actif
3. URL : `http://prometheus:9090`
4. Cliquer sur "Test" pour vérifier la connexion

### InfluxDB (Déjà configuré)
1. Dans **Data Sources**, vérifier **InfluxDB**
2. URL : `http://influxdb:8086`
3. Organization : `benchmark`
4. Bucket : `jmeter`

## 📊 Créer vos Propres Requêtes

### Exemples de Requêtes Prometheus

#### 1. Heap Memory Usage
```promql
jvm_memory_used_bytes{area="heap"}
```

#### 2. CPU Usage par Service
```promql
process_cpu_usage{service=~"jersey|springmvc|springdata"}
```

#### 3. Connexions HikariCP Actives
```promql
hikaricp_connections_active{pool="HikariPool-1"}
```

#### 4. HTTP Requests Total
```promql
rate(http_server_requests_seconds_count[1m])
```

#### 5. GC Time
```promql
rate(jvm_gc_pause_seconds_sum[1m])
```

## 🎯 Visualiser les Données en Temps Réel

### Méthode 1 : Utiliser les Dashboards Existants
1. Aller dans **Dashboards** → **Browse**
2. Sélectionner **JVM Metrics**
3. Ajuster la période en haut à droite (Last 5 minutes, Last 15 minutes, etc.)
4. Les graphiques se mettent à jour automatiquement

### Méthode 2 : Explore (Requêtes Ad-hoc)
1. Cliquer sur **Explore** (icône boussole) dans le menu de gauche
2. Sélectionner **Prometheus** comme data source
3. Entrer une requête PromQL
4. Cliquer sur "Run query"

**Exemple de requête simple** :
```promql
up{job=~"jersey|springmvc|springdata"}
```
Cette requête montre si les 3 services sont UP (1) ou DOWN (0)

## 🚀 Générer du Trafic pour Voir les Données

### Option 1 : Requêtes Manuelles (PowerShell)
```powershell
# Générer 50 requêtes sur chaque service
for ($i=1; $i -le 50; $i++) {
    curl "http://localhost:8084/api/categories?page=0&size=10" -UseBasicParsing | Out-Null
    curl "http://localhost:8083/api/categories?page=0&size=10" -UseBasicParsing | Out-Null
    curl "http://localhost:8082/api/categories?page=0&size=10" -UseBasicParsing | Out-Null
    Start-Sleep -Milliseconds 100
}
```

### Option 2 : Tests JMeter (Recommandé)
```bash
cd jmeter
jmeter -n -t scenarios/READ-heavy.jmx -l results/test.jtl
```

## 📋 Métriques Clés à Observer

### Performance
- **Response Time** : Temps de réponse moyen (devrait être < 100ms)
- **Throughput** : Requêtes/seconde (plus élevé = mieux)
- **Error Rate** : Taux d'erreur (devrait être proche de 0%)

### JVM Health
- **Heap Usage** : Ne devrait pas dépasser 80% du max
- **GC Frequency** : Collections trop fréquentes = problème
- **Thread Count** : Stable, pas de fuite de threads

### Database
- **HikariCP Active Connections** : Devrait être < max pool size
- **Connection Wait Time** : Devrait être proche de 0

## 🎨 Personnaliser les Dashboards

1. Ouvrir un dashboard existant
2. Cliquer sur l'icône **Settings** (engrenage) en haut
3. Modifier les panels ou en ajouter de nouveaux
4. Sauvegarder avec **Save dashboard**

## 🔧 Troubleshooting

### Problème : "No data" dans les graphiques
**Solution** :
1. Vérifier que les services sont UP : `docker-compose ps`
2. Vérifier Prometheus : http://localhost:9091/targets
3. Générer du trafic sur les services
4. Ajuster la période de temps dans Grafana

### Problème : Prometheus data source ne fonctionne pas
**Solution** :
1. Vérifier que Prometheus est accessible : `curl http://localhost:9091`
2. Dans Grafana, aller dans Data Sources → Prometheus → Test
3. Vérifier l'URL : `http://prometheus:9090` (nom du service Docker)

### Problème : Les dashboards ne s'affichent pas
**Solution** :
1. Vérifier que les fichiers JSON sont dans `configs/grafana/dashboards/`
2. Redémarrer Grafana : `docker-compose restart grafana`
3. Attendre 10-15 secondes pour le provisioning

## 📚 Ressources Utiles

- **Prometheus Query Language** : https://prometheus.io/docs/prometheus/latest/querying/basics/
- **Grafana Documentation** : https://grafana.com/docs/grafana/latest/
- **JVM Metrics** : https://micrometer.io/docs/registry/prometheus

## 🎯 Quick Start - Voir les Données Maintenant

1. **Ouvrir Grafana** : http://localhost:3001 (admin/admin)
2. **Aller dans Explore** (icône boussole)
3. **Entrer cette requête** :
   ```promql
   rate(http_server_requests_seconds_count{service=~"springmvc|springdata"}[1m])
   ```
4. **Cliquer sur "Run query"**
5. Vous verrez le taux de requêtes HTTP par seconde pour Spring MVC et Spring Data REST

Pour Jersey, utilisez :
```promql
jvm_memory_used_bytes{service="jersey",area="heap"}
```

---

**Note** : Les données commencent à apparaître après 15-30 secondes (scrape_interval de Prometheus).
Générez du trafic pour voir des métriques plus intéressantes !
