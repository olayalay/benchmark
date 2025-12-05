# 📊 Benchmark de Performances des Web Services REST

> Étude comparative de performances entre JAX-RS (Jersey), Spring MVC et Spring Data REST

---

## 🎯 Objectifs du Projet

Évaluer et comparer les performances de **trois approches REST** différentes :
- **Service Jersey** : JAX-RS (Jersey) + JPA/Hibernate
- **Service Spring MVC** : Spring Boot + @RestController + JPA/Hibernate  
- **Service Spring Data REST** : Spring Boot + Spring Data REST (HAL)

**Critères d'évaluation** :
- Temps de réponse (p50, p95, p99)
- Throughput (requêtes/seconde)
- Consommation mémoire (Heap, GC)
- CPU usage
- Efficacité HikariCP (connexions DB)

---

## 🏗️ Architecture du Projet

### Services Déployés

| Service | Framework | Port | Endpoint |
|---------|-----------|------|----------|
| **Jersey** | JAX-RS 2.41 + Jetty + Hibernate | 8084 | http://localhost:8084/api |
| **Spring MVC** | Spring Boot 2.7.18 + MVC | 8083 | http://localhost:8083/api |
| **Spring Data REST** | Spring Boot 2.7.18 + Data REST | 8082 | http://localhost:8082/api |

### Infrastructure

| Service | Port | Description |
|---------|------|-------------|
| **PostgreSQL** | 5432 | Base de données (100,000 items + 2,000 catégories) |
| **Prometheus** | 9091 | Collecte de métriques |
| **Grafana** | 3001 | Visualisation (admin/admin) |
| **InfluxDB** | 8086 | Backend JMeter |

### Modèle de Données

```
Category (1) ←→ (N) Item

Category: id, code, name, updated_at
Item: id, sku, name, price, stock, category_id, updated_at

Volume:
- 2,000 catégories (CAT0001 → CAT2000)
- 100,000 items (~50 items/catégorie)
```

---

## 🚀 Démarrage Rapide

### Prérequis
- Docker Desktop + Docker Compose
- PowerShell (Windows)
- 8 GB RAM minimum

### 1. Démarrer le Projet

```powershell
# Démarrer tous les services
docker-compose up -d

# Vérifier que tout fonctionne
docker-compose ps
```

**Temps de démarrage** : 2-3 minutes (première fois avec build)

### 2. Vérifier les Services REST

```powershell
# Jersey
curl "http://localhost:8084/api/categories?page=0&size=5"

# Spring MVC
curl "http://localhost:8083/api/categories?page=0&size=5"

# Spring Data REST
curl "http://localhost:8082/api/categories?page=0&size=5"
```

### 3. Accéder à Grafana

1. **Ouvrir** : http://localhost:3001
2. **Login** : `admin` / `admin`
3. **Dashboard** : Dashboards → REST Services Performance Benchmark

### 4. Générer du Trafic

```powershell
# Générer 100 requêtes sur chaque service
.\generate_traffic.ps1 -RequestCount 100
```

### 5. Arrêter le Projet

```powershell
docker-compose down
```

---

## 📊 Résultats du Benchmark

### Performance Comparative (GET /categories)

| Service | Avg (ms) | P95 (ms) | Performance |
|---------|----------|----------|-------------|
| 🥇 **Jersey** | **20.1** | **27** | **Baseline** |
| 🥈 **Spring MVC** | 31.24 | 49 | -55% |
| 🥉 **Spring Data REST** | 80.9 | 136 | -302% |

### Points Clés
- ✅ **Jersey** est 55% plus rapide que Spring MVC
- ✅ **Jersey** est 302% plus rapide que Spring Data REST
- ⚠️ **Spring Data REST** a un overhead HAL JSON important (2824 bytes vs 429 bytes)

---

## 📁 Structure du Projet

```
Benchmark-REST/
├── services/
│   ├── service-jersey/          # JAX-RS + Jetty + Hibernate
│   ├── service-springmvc/        # Spring Boot + MVC
│   └── service-springdata/       # Spring Data REST + HAL
├── database/
│   └── init.sql                  # Script d'initialisation (100k rows)
├── jmeter/
│   ├── scenarios/                # Scénarios de test JMeter
│   └── data/                     # Données de test CSV/JSON
├── configs/
│   ├── prometheus.yml            # Configuration Prometheus
│   └── grafana/                  # Dashboards et datasources
├── docker-compose.yml            # Stack complète (7 services)
├── generate_traffic.ps1          # Script de génération de trafic
├── create_dashboard.ps1          # Script de création dashboard
├── BENCHMARK_REPORT.md           # Rapport détaillé des résultats
├── GRAFANA_QUICK_START.md        # Guide Grafana
└── README.md                     # Ce fichier
```

---

## 🔧 Configuration Technique

### JVM
- **Version** : Java 17 (eclipse-temurin)
- **GC** : G1GC (default)
- **Heap** : Default settings

### Connection Pool (HikariCP)
- **minimumIdle** : 10
- **maximumPoolSize** : 20

### Hibernate
- **Cache** : Désactivé (2nd level + query cache)
- **open-in-view** : false
- **Optimisations** : JOIN FETCH pour éviter N+1

---

## 📈 Monitoring avec Grafana

### Dashboard Créé Automatiquement

Le dashboard "REST Services Performance Benchmark" inclut :

1. **Heap Memory Usage** - Mémoire heap par service
2. **Services Status** - État des services (UP/DOWN)
3. **HTTP Requests per Second** - Taux de requêtes
4. **CPU Usage** - Utilisation CPU
5. **Database Connections** - Connexions HikariCP
6. **Garbage Collection Time** - Temps GC
7. **JVM Threads** - Nombre de threads
8. **HTTP Response Time** - Temps de réponse moyen

### Accès
- **URL** : http://localhost:3001
- **Login** : admin / admin
- **Dashboard** : Dashboards → REST Services Performance Benchmark

### Utiliser Explore

Si le dashboard est vide, utilisez **Explore** :

1. Cliquer sur **Explore** (🧭) dans le menu
2. Essayer ces requêtes :

```promql
# Vérifier les services
up{job=~"jersey|springmvc|springdata"}

# Mémoire heap
jvm_memory_used_bytes{area="heap"}

# Requêtes HTTP
rate(http_server_requests_seconds_count[1m])

# CPU
process_cpu_usage
```

---

## 🧪 Tests de Performance

### Générer du Trafic

```powershell
# Simple
.\generate_traffic.ps1 -RequestCount 50

# Intensif
.\generate_traffic.ps1 -RequestCount 200

# Continu
while ($true) { 
    .\generate_traffic.ps1 -RequestCount 50
    Start-Sleep -Seconds 5 
}
```

### Tests JMeter (Optionnel)

```bash
cd jmeter
jmeter -n -t scenarios/READ-heavy.jmx -l results/test.jtl
```

---

## 🎯 Recommandations par Use Case

### Choisir Jersey si :
- ⚡ Performance maximale requise
- 🎯 Latence faible critique (APIs temps réel)
- 🪶 Microservices légers souhaités
- 🔧 Contrôle total nécessaire

### Choisir Spring MVC si :
- ⚖️ Équilibre performance/productivité souhaité
- 🏢 Application d'entreprise standard
- 🔄 Écosystème Spring déjà utilisé
- 💼 Logique métier complexe à gérer

### Choisir Spring Data REST si :
- 🚀 Développement rapide prioritaire
- 🔗 HATEOAS/HAL requis
- 📊 Prototypage ou API interne
- 🎨 Productivité > Performance

---

## 🔍 Endpoints REST Disponibles

### Categories

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/api/categories` | Liste paginée |
| GET | `/api/categories/{id}` | Détail catégorie |
| GET | `/api/categories/{id}/items` | Items d'une catégorie |
| POST | `/api/categories` | Créer catégorie |
| PUT | `/api/categories/{id}` | Modifier catégorie |
| DELETE | `/api/categories/{id}` | Supprimer catégorie |

### Items

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| GET | `/api/items` | Liste paginée |
| GET | `/api/items?categoryId=X` | Filtrer par catégorie |
| GET | `/api/items/{id}` | Détail item |
| POST | `/api/items` | Créer item |
| PUT | `/api/items/{id}` | Modifier item |
| DELETE | `/api/items/{id}` | Supprimer item |

**Pagination** : `?page=0&size=10`

---

## 🐛 Troubleshooting

### Problème : Services ne démarrent pas

```powershell
# Vérifier les logs
docker-compose logs

# Rebuild complet
docker-compose down
docker-compose up -d --build
```

### Problème : Port déjà utilisé

```powershell
# Arrêter les conteneurs existants
docker stop $(docker ps -aq)

# Ou changer les ports dans docker-compose.yml
```

### Problème : PostgreSQL ne charge pas les données

```powershell
# Vérifier les logs
docker-compose logs postgres

# Réinitialiser
docker-compose down -v
docker-compose up -d
```

### Problème : Grafana affiche "No data"

**Solution 1** : Utiliser Explore
1. Aller dans Explore (🧭)
2. Essayer : `up{job=~"jersey|springmvc|springdata"}`

**Solution 2** : Vérifier Prometheus
1. Ouvrir http://localhost:9091/targets
2. Vérifier que les 3 services sont "UP"

**Solution 3** : Générer du trafic
```powershell
.\generate_traffic.ps1 -RequestCount 100
```

### Problème : Dashboard vide

Le dashboard a été créé automatiquement. Si vide :
1. Recréer : `.\create_dashboard.ps1`
2. Ou utiliser Explore directement

---

## 📚 Documentation Complémentaire

- **BENCHMARK_REPORT.md** - Rapport détaillé des résultats
- **GRAFANA_QUICK_START.md** - Guide complet Grafana
- **GRAFANA_GUIDE.md** - Documentation avancée Grafana

---

## 🎓 Optimisations Appliquées

### 1. JOIN FETCH pour éviter N+1
```java
@Query(value = "SELECT DISTINCT i FROM Item i LEFT JOIN FETCH i.category",
       countQuery = "SELECT COUNT(DISTINCT i) FROM Item i")
Page<Item> findAllWithCategory(Pageable pageable);
```

### 2. @JsonIgnore pour éviter LazyInitializationException
```java
@OneToMany(mappedBy = "category", fetch = FetchType.LAZY)
@JsonIgnore
private List<Item> items;
```

### 3. Cache Hibernate désactivé
```properties
hibernate.cache.use_second_level_cache=false
hibernate.cache.use_query_cache=false
```

---

## 📊 Métriques Prometheus Disponibles

### Métriques JVM
- `jvm_memory_used_bytes` - Mémoire utilisée
- `jvm_memory_max_bytes` - Mémoire max
- `jvm_threads_live_threads` - Threads actifs
- `jvm_gc_pause_seconds_sum` - Temps GC

### Métriques HTTP (Spring)
- `http_server_requests_seconds_count` - Nombre de requêtes
- `http_server_requests_seconds_sum` - Temps total
- `http_server_requests_seconds_max` - Temps max

### Métriques HikariCP
- `hikaricp_connections_active` - Connexions actives
- `hikaricp_connections_idle` - Connexions idle
- `hikaricp_connections_pending` - Connexions en attente

### Métriques Système
- `process_cpu_usage` - CPU usage
- `system_cpu_usage` - System CPU
- `process_uptime_seconds` - Uptime

---

## 🔗 URLs Utiles

| Service | URL |
|---------|-----|
| **Jersey API** | http://localhost:8084/api/categories |
| **Spring MVC API** | http://localhost:8083/api/categories |
| **Spring Data REST API** | http://localhost:8082/api/categories |
| **Grafana** | http://localhost:3001 (admin/admin) |
| **Prometheus** | http://localhost:9091 |
| **InfluxDB** | http://localhost:8086 |

---

## 📝 Conclusion

### Résultats Principaux

🥇 **Jersey (JAX-RS)** - Champion de la performance (20.1ms avg)
- ✅ Meilleure performance brute
- ✅ Latence minimale stable
- ✅ Léger et rapide
- ⚠️ Plus de code boilerplate

🥈 **Spring MVC** - Meilleur compromis (31.24ms avg)
- ✅ Bon équilibre performance/productivité
- ✅ HikariCP intégré
- ✅ Écosystème Spring complet
- ⚠️ 55% plus lent que Jersey

🥉 **Spring Data REST** - Roi de la productivité (80.9ms avg)
- ✅ Développement ultra-rapide
- ✅ HATEOAS automatique
- ✅ Endpoints générés
- ⚠️ 302% plus lent que Jersey
- ⚠️ Overhead HAL JSON important

### Recommandation Finale

- **Performance pure** → Jersey
- **Production standard** → Spring MVC
- **Prototypage rapide** → Spring Data REST

---

## 👥 Auteur

**Projet Académique**  
Architecture des Services Web REST  
Novembre 2025

---

## 📄 Licence

Projet éducatif - Libre d'utilisation

---

## ✅ Checklist de Vérification

Avant de considérer le projet comme complet :

- [x] Docker Compose lance les 7 services
- [x] PostgreSQL contient 100,000 items
- [x] Les 3 services REST répondent
- [x] Prometheus scrape les 3 services
- [x] Grafana est accessible
- [x] Dashboard créé et fonctionnel
- [x] Script de génération de trafic fonctionne
- [x] Résultats de benchmark disponibles
- [x] Documentation complète

---

**🎉 Le projet est opérationnel et prêt à l'emploi !**

Pour démarrer : `docker-compose up -d` puis ouvrir http://localhost:3001
