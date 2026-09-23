# Immo Togo

MVP mobile et web responsive de mise en relation directe entre propriétaires et chercheurs de logements. L’application ne collecte aucun paiement : le contact se fait par appel ou WhatsApp.

## Contenu

- `backend/` : API REST Spring Boot 3 / Java 21, JWT, JPA, Flyway, PostgreSQL et Cloudinary.
- `mobile/` : application Flutter Android et Web, état géré avec Riverpod.
- `docker-compose.yml` : PostgreSQL + API pour le développement local.
- `backend/src/main/resources/db/migration/` : schéma SQL versionné et index optimisés pour les filtres.

## Démarrage rapide

1. Copier `.env.example` vers `.env` et renseigner un secret JWT Base64 ainsi que les identifiants Cloudinary.
2. Lancer l’infrastructure : `docker compose up --build`.
3. Dans `mobile/`, lancer Android avec :

   ```bash
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api
   ```

   Pour Flutter Web, utiliser `http://localhost:8080/api`.

   En production, définir obligatoirement une URL d’API HTTPS avec `--dart-define=API_BASE_URL=https://api.votre-domaine.tg/api`. Le trafic HTTP Android n’est activé que pour faciliter les essais avec le backend local et doit être désactivé pour une publication en boutique.

Sans Docker, créer une base `immo_togo`, définir `DATABASE_URL`, `DATABASE_USER` et `DATABASE_PASSWORD`, puis exécuter `mvn spring-boot:run` dans `backend/`.

### PostgreSQL local sous Windows

Le projet utilise l’instance PostgreSQL 18 principale sur `127.0.0.1:5432`. Les données sont conservées dans `C:\Program Files\PostgreSQL\18\data` et les identifiants applicatifs sont dans le fichier local `.env`, ignoré par Git.

```powershell
# Démarrer uniquement PostgreSQL
.\scripts\start-database.ps1

# Démarrer PostgreSQL puis l’API avec les variables de .env
.\scripts\start-backend.ps1

# PostgreSQL est géré automatiquement par le service Windows postgresql-x64-18

# Vérifier puis enregistrer les identifiants Cloudinary sans afficher le secret
.\scripts\configure-cloudinary.ps1
```

Le compte `immo_app` n’est ni superutilisateur, ni autorisé à créer d’autres bases ou rôles. Il est limité à 20 connexions, tandis que le pool Hikari de l’API est limité à 10.

## Principaux endpoints

| Méthode | Route | Accès | Usage |
|---|---|---|---|
| `POST` | `/api/auth/register` | Public | Créer un compte propriétaire |
| `POST` | `/api/auth/login` | Public | Obtenir un JWT |
| `GET` | `/api/listings` | Public | Rechercher et filtrer les annonces disponibles |
| `GET` | `/api/listings/{id}` | Public | Consulter une annonce |
| `GET/POST` | `/api/owner/listings` | JWT | Lister ou créer ses annonces |
| `PUT/DELETE` | `/api/owner/listings/{id}` | JWT | Modifier ou supprimer une annonce |
| `PATCH` | `/api/owner/listings/{id}/status` | JWT | Passer à Disponible, Loué ou Masqué |
| `POST` | `/api/owner/media/images` | JWT | Envoyer une image vers Cloudinary |
| `GET` | `/actuator/health` | Public | Vérifier que l’API et la base répondent |

Filtres publics : `type`, `city`, `neighborhood`, `maxPrice`, `electricity`, `sanitary`, `garage`, `maxDepositMonths`, plus la pagination Spring `page`, `size` et `sort`.

## Vérifications

```bash
cd mobile
flutter analyze
flutter test

cd ../backend
mvn test
```

Le stockage média est isolé derrière `MediaService`, ce qui permet de remplacer Cloudinary par Supabase Storage sans modifier les contrôleurs d’annonces.

L’espace propriétaire comprend la création guidée, la modification, la suppression, le changement de disponibilité et la déconnexion. La recherche publique prend en charge le type de bien, la localisation, le budget, le compteur électrique, les sanitaires, le garage et la caution maximale.

La localisation combine ville, quartier, repère proche et coordonnées GPS facultatives. Le propriétaire peut récupérer sa position depuis le téléphone et le chercheur peut ensuite ouvrir l’emplacement dans Google Maps. Les annonces acceptent de 1 à 6 photos prises avec la caméra ou choisies dans la galerie, avec aperçu et suppression avant publication.
