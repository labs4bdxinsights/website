# Déploiement de BDX Insights sur WordPress OVH

Le site source est dans `dist/`. GitHub Actions en fait un thème WordPress. Sur OVH, le script gère uniquement le dossier `wp-content/themes/bdx-insights`. La première activation se fait dans WordPress.

## 1. Vérifier le domaine et WordPress

Dans OVHcloud, sous **Web Cloud → Hébergements → Multisite**, vérifie que `bdxinsights.com` et `www.bdxinsights.com` utilisent le dossier racine de cette installation WordPress et que SSL est activé pour les deux. Dans WordPress, vérifie les deux adresses sous **Réglages → Général**. L’API REST indiquait une adresse WordPress en HTTP et une adresse du site en HTTPS lors de l’audit. Vérifie si `WP_SITEURL` ou `WP_HOME` sont imposées par la configuration avant de corriger les adresses. Active la redirection HTTP vers HTTPS après validation du certificat et des adresses.

```bash
bash scripts/check-dns.sh
curl -sSI http://bdxinsights.com/
curl -fsS 'https://bdxinsights.com/?rest_route=%2F'
```

Les deux noms répondaient en HTTPS lors de l’audit. `www` redirigeait vers le domaine principal. Les enregistrements publics observés étaient `145.239.37.162` (A) et `2001:41d0:301::30` (AAAA), avec `dns200.anycast.me` et `ns200.anycast.me` comme serveurs DNS de la zone. L’URL technique OVH est un alias de `cluster130.hosting.ovh.net`.

## 2. Préparer l’accès OVH

Fais une sauvegarde OVH des fichiers et de la base WordPress. Dans **Hébergements → FTP-SSH**, relève l’hôte SSH et l’utilisateur, puis vérifie que ton offre permet une session SSH et l’authentification par clé publique. Configure une clé dédiée au déploiement. Depuis une session SSH, relève le chemin absolu avec `pwd` dans le dossier qui contient `wp-load.php`. Vérifie aussi les droits d’écriture sur `wp-content/themes` et la disponibilité de `tar` et `mktemp`.

Vérifie la clé d’hôte SSH auprès d’une source de confiance (OVH ou une connexion déjà vérifiée) et prépare la ligne `known_hosts` correspondante. Une clé d’hôte pour un port différent de 22 utilise le format `[hôte]:port`. Si l’offre est limitée à FTP/SFTP sans shell SSH, utilise le ZIP de l’étape suivante via WordPress. L’automatisation SSH nécessite une offre compatible.

## 3. Configurer GitHub

Dans **Settings → Environments**, crée l’environnement `ovh-production`. Restreins-le à `main` si l’option est disponible. Ajoute ces **variables d’environnement**.

| Variable | Valeur |
| --- | --- |
| `OVH_SSH_HOST` | Hôte SSH indiqué par OVH |
| `OVH_SSH_PORT` | Port SSH si différent de 22 |
| `OVH_SSH_USER` | Utilisateur SSH |
| `OVH_WORDPRESS_ROOT` | Chemin absolu contenant `wp-load.php` |

Ajoute les **secrets d’environnement** `OVH_SSH_PRIVATE_KEY` (la clé privée dédiée) et `OVH_SSH_KNOWN_HOSTS` (la ligne vérifiée). GitHub Actions utilise une clé compatible avec un lancement SSH non interactif. Saisis les valeurs directement dans GitHub.

## 4. Installer, tester et automatiser

1. Ouvre **Actions → WordPress OVH**. La CI valide les fichiers PHP et JavaScript et produit `bdx-insights.zip` et `bdx-insights.tar.gz`. Tu peux installer le ZIP via **Apparence → Thèmes → Ajouter → Téléverser un thème**.
2. Pour un déploiement SSH, sélectionne **Run workflow** sur `main`, coche l’option de déploiement et lance l’exécution. Le job vérifie le DNS et le certificat, installe le thème et vérifie via HTTPS que le marqueur de version correspond au SHA Git.
3. Dans **Apparence → Thèmes**, prévisualise puis active **BDX Insights** quand tu es prêt. Vérifie l’accueil, la page Claude à `/?bdx_page=claude`, la fiche partenaire à `/?bdx_page=partner-brief` et les liens de contact. L’accès à l’administration WordPress reste disponible.
4. Après un premier déploiement réussi, ajoute la **variable du dépôt** (Settings → Secrets and variables → Actions → Variables) `OVH_AUTO_DEPLOY=true`. Les prochains pushes sur `main` déploieront le thème automatiquement.

Pour revenir au site WordPress précédent après la première activation, réactive l’ancien thème. Pour annuler une mise à jour de BDX Insights, fais un `git revert` du changement sur `main`, puis relance le déploiement. Le script garde aussi la copie précédente dans `wp-content/themes/.bdx-insights-previous`.

## 5. Gérer le DNS dans Terraform, si souhaité

Les enregistrements existent déjà. Pour les placer sous gestion Terraform, relève dans l’API OVH les ID et TTL exacts de chaque enregistrement A et AAAA de l’apex et de `www`. Utilise des identifiants OVH à accès limité à la zone et configure-les hors Git avec les variables `OVH_APPLICATION_KEY`, `OVH_APPLICATION_SECRET` et `OVH_CONSUMER_KEY`. Le fournisseur est configuré pour OVH Europe.

```bash
cd infra/dns
cp web.example.tfvars web.tfvars
# Adapter les TTL et valeurs aux enregistrements OVH observés.
terraform init
terraform import -var-file=web.tfvars 'ovh_domain_zone_record.web["apex_a"]' 'ID_APEX_A.bdxinsights.com'
terraform import -var-file=web.tfvars 'ovh_domain_zone_record.web["apex_aaaa"]' 'ID_APEX_AAAA.bdxinsights.com'
terraform import -var-file=web.tfvars 'ovh_domain_zone_record.web["www_a"]' 'ID_WWW_A.bdxinsights.com'
terraform import -var-file=web.tfvars 'ovh_domain_zone_record.web["www_aaaa"]' 'ID_WWW_AAAA.bdxinsights.com'
terraform plan -var-file=web.tfvars
```

Le premier plan doit afficher **No changes**. Si Terraform veut créer ou remplacer une entrée existante, vérifie les imports et les TTL avant tout `apply`. Si plusieurs personnes gèrent la zone, configure un état distant avec verrouillage avant l’import. Pour une future modification DNS planifiée, relis puis applique le plan et relance `scripts/check-dns.sh`. Les paramètres Multisite, le certificat OVH et les autres entrées DNS restent gérés dans OVH.
