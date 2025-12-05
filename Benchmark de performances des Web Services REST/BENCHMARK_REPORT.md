# 📊 Rapport de Benchmark - REST API Performance Comparison

**Date:** 6 Novembre 2025  
**Projet:** Benchmark de performances des Web Services REST  

---

## 🎯 Objectif

Comparer les performances de 3 implémentations REST différentes :
- **Jersey (JAX-RS + Hibernate)**
- **Spring MVC REST**
- **Spring Data REST**

---

## 🏗️ Architecture Testée

### Services Déployés

| Service | Framework | Port | Endpoint Base |
|---------|-----------|------|---------------|
| Jersey | JAX-RS 2.41 + Jetty 9 + Hibernate 5.6.15 | 8080 | `/api` |
| Spring MVC | Spring Boot 2.7.18 + Spring MVC | 8083 | `/api` |
| Spring Data REST | Spring Boot 2.7.18 + Spring Data REST | 8082 | `/api` |

### Infrastructure

- **Database:** PostgreSQL 14 (100,000 items + 2,000 categories)
- **Connection Pool:** HikariCP (min=10, max=20) - Spring services
- **JVM:** OpenJDK 17 (Alpine Linux)
- **Monitoring:** Prometheus + Grafana
- **Container:** Docker Compose

### Configuration Commune

- **Cache désactivé:** Hibernate 2nd level cache OFF, Query cache OFF
- **Pagination:** Taille par défaut = 10 items
- **Lazy Loading:** FetchType.LAZY avec @JsonIgnore pour éviter N+1
- **JOIN FETCH:** Requêtes optimisées avec countQuery séparé

---

## 📈 Résultats du Benchmark

### Test 1: GET /categories (50 requêtes)

**Scénario:** Récupération paginée de catégories (page=0, size=10)

| Service | Avg (ms) | Min (ms) | Max (ms) | P95 (ms) | Performance Rank |
|---------|----------|----------|----------|----------|------------------|
| **Jersey** | **20.1** | **14** | 76 | **27** | 🥇 **1er** |
| **Spring MVC** | 31.24 | 19 | 138 | 49 | 🥈 **2ème** |
| **Spring Data REST** | 80.9 | 47 | 189 | 136 | 🥉 **3ème** |

**Analyse:**
- ✅ **Jersey** est **55% plus rapide** que Spring MVC
- ✅ **Jersey** est **302% plus rapide** que Spring Data REST
- ⚠️ **Spring Data REST** génère du JSON HAL (overhead sérialisation)

---

## 🔍 Analyse Détaillée

### 1. Jersey (JAX-RS + Hibernate)

**Avantages:**
- ✅ **Meilleure performance brute** (20.1 ms avg)
- ✅ **Latence minimale stable** (14 ms min)
- ✅ **Contrôle total** sur les endpoints
- ✅ **Léger** - Pas de magie Spring

**Inconvénients:**
- ⚠️ Plus de code boilerplate (DAOs manuels)
- ⚠️ Configuration Hibernate manuelle
- ⚠️ Pas de HikariCP intégré (pool par défaut)

**Use Case Idéal:**
- Applications haute performance
- Microservices légers
- APIs avec besoins spécifiques

---

### 2. Spring MVC REST

**Avantages:**
- ✅ **Bon équilibre performance/productivité** (31.24 ms avg)
- ✅ **HikariCP intégré** (meilleure gestion connections)
- ✅ **Contrôle total** sur la logique métier
- ✅ **Écosystème Spring** complet

**Inconvénients:**
- ⚠️ 55% plus lent que Jersey
- ⚠️ Overhead Spring Framework

**Use Case Idéal:**
- Applications d'entreprise
- Besoin de contrôle fin sur les endpoints
- Équilibre entre productivité et performance

---

### 3. Spring Data REST

**Avantages:**
- ✅ **Développement ultra-rapide** (HATEOAS automatique)
- ✅ **Endpoints générés automatiquement**
- ✅ **HAL JSON** (navigation hypermedia)
- ✅ **Pagination/sorting** out-of-the-box

**Inconvénients:**
- ⚠️ **Performance la plus faible** (80.9 ms avg)
- ⚠️ **302% plus lent** que Jersey
- ⚠️ **Overhead HAL JSON** (payload plus lourd)
- ⚠️ Moins de contrôle sur les endpoints

**Use Case Idéal:**
- Prototypes rapides
- APIs internes
- Projets où productivité > performance

---

## 📊 Graphique de Performance

```
Temps de réponse moyen (ms) - Plus bas = meilleur
┌─────────────────────────────────────────────────────────┐
│                                                         │
│ Jersey          ████ 20.1 ms                            │
│                                                         │
│ Spring MVC      ███████ 31.24 ms                        │
│                                                         │
│ Spring Data     ████████████████ 80.9 ms                │
│                                                         │
└─────────────────────────────────────────────────────────┘
      0      20      40      60      80     100
```

---

## 🎯 Recommandations

### Choisir Jersey si:
- ⚡ **Performance maximale** requise
- 🎯 **Latence faible** critique (APIs temps réel)
- 🪶 **Microservices légers** souhaités
- 🔧 **Contrôle total** nécessaire

### Choisir Spring MVC si:
- ⚖️ **Équilibre performance/productivité** souhaité
- 🏢 **Application d'entreprise** standard
- 🔄 **Écosystème Spring** déjà utilisé
- 💼 **Logique métier complexe** à gérer

### Choisir Spring Data REST si:
- 🚀 **Développement rapide** prioritaire
- 🔗 **HATEOAS/HAL** requis
- 📊 **Prototypage** ou API interne
- 🎨 **Productivité** > Performance

---

## 🔧 Configuration des Tests

### Données de Test
- **Categories:** 2,000 entrées
- **Items:** 100,000 entrées
- **Relation:** Category ← 1:N → Items

### Paramètres JVM
- **Heap:** Default (temurin-17-alpine)
- **GC:** G1GC (default Java 17)

### Endpoints Testés
```
GET  /api/categories?page=0&size=10
GET  /api/items?page=0&size=10
GET  /api/categories/{id}
POST /api/categories
```

---

## 📝 Conclusion

**Classement Final:**

🥇 **1. Jersey (JAX-RS)** - Champion de la performance  
🥈 **2. Spring MVC** - Meilleur compromis  
🥉 **3. Spring Data REST** - Roi de la productivité  

**Résumé:**
- Pour **performance pure**: Jersey
- Pour **production standard**: Spring MVC
- Pour **prototypage rapide**: Spring Data REST

---

## 🔗 Ressources

- **Projet GitHub:** [À compléter]
- **Grafana Dashboard:** http://localhost:3001
- **Prometheus:** http://localhost:9091
- **Endpoints:**
  - Jersey: http://localhost:8080/api
  - Spring MVC: http://localhost:8083/api
  - Spring Data: http://localhost:8082/api

---

## 📌 Notes Techniques

### Optimisations Appliquées

1. **Hibernate Cache Désactivé**
   ```properties
   hibernate.cache.use_second_level_cache=false
   hibernate.cache.use_query_cache=false
   ```

2. **JOIN FETCH avec countQuery séparé**
   ```java
   @Query(value = "SELECT DISTINCT i FROM Item i LEFT JOIN FETCH i.category",
          countQuery = "SELECT COUNT(DISTINCT i) FROM Item i")
   Page<Item> findAllWithCategory(Pageable pageable);
   ```

3. **@JsonIgnore pour éviter LazyInitializationException**
   ```java
   @OneToMany(mappedBy = "category", fetch = FetchType.LAZY)
   @JsonIgnore
   private List<Item> items;
   ```

---

**Généré le:** 6 Novembre 2025  
**Environnement:** Docker Compose + PostgreSQL 14 + Java 17
