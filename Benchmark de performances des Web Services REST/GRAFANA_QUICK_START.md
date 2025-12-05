# 🚀 Grafana Quick Start - Voir les Données Immédiatement

## ⚠️ Les Dashboards Pré-configurés Ne Fonctionnent Pas

Les fichiers JSON des dashboards ont un problème de format. **Pas de problème !** Vous pouvez voir les données immédiatement avec **Explore**.

## ✅ Solution : Utiliser Explore (Plus Simple)

### Étape 1 : Ouvrir Grafana
- URL : http://localhost:3001
- Login : `admin`
- Password : `admin`

### Étape 2 : Aller dans Explore
1. Cliquer sur l'icône **Explore** (🧭 boussole) dans le menu de gauche
2. Vérifier que **Prometheus** est sélectionné comme data source en haut

### Étape 3 : Essayer Ces Requêtes

#### 📊 Requête 1 : Vérifier que les services sont UP
```promql
up{job=~"jersey|springmvc|springdata"}
```
**Résultat attendu** : 3 lignes avec valeur = 1 (UP)

#### 💾 Requête 2 : Heap Memory Usage
```promql
jvm_memory_used_bytes{area="heap"}
```
**Résultat** : Mémoire heap utilisée par chaque service

#### 🔥 Requête 3 : HTTP Request Rate (Spring services seulement)
```promql
rate(http_server_requests_seconds_count{service=~"springmvc|springdata"}[1m])
```
**Résultat** : Nombre de requêtes HTTP par seconde

#### ⚡ Requête 4 : CPU Usage
```promql
process_cpu_usage
```
**Résultat** : Utilisation CPU de chaque service

#### 🔌 Requête 5 : HikariCP Active Connections
```promql
hikaricp_connections_active
```
**Résultat** : Connexions DB actives (Spring services)

#### 🗑️ Requête 6 : Garbage Collection Time
```promql
rate(jvm_gc_pause_seconds_sum[1m])
```
**Résultat** : Temps passé en GC par seconde

### Étape 4 : Ajuster la Période
En haut à droite, sélectionnez :
- **Last 5 minutes** - Pour voir les données récentes
- **Last 15 minutes** - Pour plus d'historique
- **Last 1 hour** - Pour une vue d'ensemble

### Étape 5 : Générer Plus de Trafic
Pour voir des graphiques plus intéressants :
```powershell
.\generate_traffic.ps1 -RequestCount 100
```

## 📈 Créer Votre Propre Dashboard (Optionnel)

### Méthode Manuelle (Recommandée)

1. **Cliquer sur** le "+" dans le menu de gauche
2. **Sélectionner** "Create Dashboard"
3. **Cliquer sur** "Add visualization"
4. **Sélectionner** "Prometheus" comme data source
5. **Entrer une requête** (par exemple : `jvm_memory_used_bytes{area="heap"}`)
6. **Personnaliser** le panel (titre, type de graphique, etc.)
7. **Cliquer sur** "Apply"
8. **Sauvegarder** le dashboard avec "Save dashboard" (icône disquette)

### Panels Recommandés

#### Panel 1 : Heap Memory
- **Requête** : `jvm_memory_used_bytes{area="heap"}`
- **Type** : Time series
- **Titre** : "Heap Memory Usage"

#### Panel 2 : HTTP Requests
- **Requête** : `rate(http_server_requests_seconds_count[1m])`
- **Type** : Time series
- **Titre** : "HTTP Requests per Second"

#### Panel 3 : CPU Usage
- **Requête** : `process_cpu_usage`
- **Type** : Time series
- **Titre** : "CPU Usage"

#### Panel 4 : Services Status
- **Requête** : `up{job=~"jersey|springmvc|springdata"}`
- **Type** : Stat
- **Titre** : "Services Status"

## 🎯 Exemple Complet : Voir les Données Maintenant

1. **Ouvrir** http://localhost:3001
2. **Login** : admin / admin
3. **Cliquer** sur Explore (🧭)
4. **Coller** :
   ```promql
   jvm_memory_used_bytes{area="heap"}
   ```
5. **Cliquer** "Run query"
6. **Changer** en haut à droite : "Last 5 minutes"

**Vous devriez voir 3 lignes** :
- Une pour Jersey
- Une pour Spring MVC
- Une pour Spring Data REST

## 🔍 Vérifier que Prometheus Collecte les Données

### Méthode 1 : Via Prometheus UI
1. Ouvrir http://localhost:9091
2. Aller dans "Status" → "Targets"
3. Vérifier que les 3 services sont "UP"

### Méthode 2 : Via curl
```powershell
curl "http://localhost:9091/api/v1/query?query=up"
```

## 🐛 Troubleshooting

### Problème : "No data" dans Explore
**Solutions** :
1. Vérifier que les services sont UP : `docker-compose ps`
2. Générer du trafic : `.\generate_traffic.ps1 -RequestCount 50`
3. Attendre 15-30 secondes (scrape interval de Prometheus)
4. Vérifier Prometheus : http://localhost:9091/targets

### Problème : Erreur "Failed to query"
**Solutions** :
1. Vérifier la syntaxe de la requête PromQL
2. Vérifier que Prometheus est accessible
3. Essayer une requête simple : `up`

### Problème : Seulement 2 services au lieu de 3
**Explication** : Jersey utilise JMX Exporter, les métriques ont des noms différents.

**Pour Jersey** :
```promql
jvm_memory_bytes_used{area="heap",job="jersey"}
```

**Pour Spring MVC et Spring Data REST** :
```promql
jvm_memory_used_bytes{area="heap",service=~"springmvc|springdata"}
```

## 📊 Métriques Disponibles par Service

### Jersey (JMX Exporter)
- `jvm_memory_bytes_used` - Mémoire
- `jvm_threads_current` - Threads
- `jvm_gc_collection_seconds_sum` - GC time

### Spring MVC & Spring Data REST (Actuator)
- `jvm_memory_used_bytes` - Mémoire
- `http_server_requests_seconds_count` - Requêtes HTTP
- `hikaricp_connections_active` - Connexions DB
- `process_cpu_usage` - CPU

## 🎨 Créer un Dashboard Complet (5 minutes)

1. **Créer un nouveau dashboard** : "+" → "Create Dashboard"
2. **Ajouter 4 panels** avec ces requêtes :

**Panel 1 - Heap Memory** :
```promql
jvm_memory_used_bytes{area="heap"} or jvm_memory_bytes_used{area="heap"}
```

**Panel 2 - HTTP Requests** :
```promql
rate(http_server_requests_seconds_count[1m])
```

**Panel 3 - CPU Usage** :
```promql
process_cpu_usage or rate(process_cpu_seconds_total[1m])
```

**Panel 4 - Services UP** :
```promql
up{job=~"jersey|springmvc|springdata"}
```

3. **Organiser** les panels en grille
4. **Sauvegarder** : "Save dashboard" → Nom : "REST Services Monitoring"

---

## ✅ Résumé

**Les dashboards pré-configurés ne fonctionnent pas**, mais vous pouvez :
1. ✅ Utiliser **Explore** pour voir les données immédiatement
2. ✅ Créer votre propre dashboard en 5 minutes
3. ✅ Toutes les métriques sont disponibles dans Prometheus

**Commencez par Explore** - C'est le plus simple ! 🚀
