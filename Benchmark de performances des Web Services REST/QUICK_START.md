# 🚀 Quick Start - 5 Minutes

## 1️⃣ Démarrer le Projet (2 min)

```powershell
docker-compose up -d
```

Attendez que tous les services démarrent (vérifier avec `docker-compose ps`)

---

## 2️⃣ Tester les APIs (1 min)

```powershell
# Jersey
curl "http://localhost:8084/api/categories?page=0&size=5"

# Spring MVC
curl "http://localhost:8083/api/categories?page=0&size=5"

# Spring Data REST
curl "http://localhost:8082/api/categories?page=0&size=5"
```

---

## 3️⃣ Générer du Trafic (1 min)

```powershell
.\generate_traffic.ps1 -RequestCount 50
```

---

## 4️⃣ Voir les Données dans Grafana (1 min)

1. **Ouvrir** : http://localhost:3001
2. **Login** : `admin` / `admin`
3. **Méthode 1** : Dashboards → REST Services Performance Benchmark
4. **Méthode 2** : Explore (🧭) → Essayer : `jvm_memory_used_bytes{area="heap"}`

---

## 🎯 URLs Importantes

| Service | URL |
|---------|-----|
| Jersey | http://localhost:8084/api/categories |
| Spring MVC | http://localhost:8083/api/categories |
| Spring Data REST | http://localhost:8082/api/categories |
| Grafana | http://localhost:3001 (admin/admin) |
| Prometheus | http://localhost:9091 |

---

## 🛑 Arrêter

```powershell
docker-compose down
```

---

## 📊 Résultats Attendus

- **Jersey** : ~20ms (le plus rapide)
- **Spring MVC** : ~31ms (bon compromis)
- **Spring Data REST** : ~81ms (le plus lent mais plus productif)

---

**C'est tout ! Projet prêt en 5 minutes.** 🎉

Pour plus de détails, voir **README_FINAL.md**
