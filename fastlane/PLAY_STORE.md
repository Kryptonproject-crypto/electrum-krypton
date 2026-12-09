# Publier Krypton Wallet sur Google Play

Ce guide suit l'ordre de la Play Console. Tout ce qu'il faut téléverser est dans ce dépôt :

| Élément | Fichier |
|---|---|
| App Bundle (`.aab`) | GitHub Actions > *builds* > dernier run > artefact `krypton-wallet-aab-arm64-v8a-…` |
| APK (installation directe) | artefact `krypton-wallet-apk-arm64-v8a-…` |
| Titre, descriptions (fr, en, es, zh) | `fastlane/metadata/android/<langue>/title.txt`, `short_description.txt`, `full_description.txt` |
| Notes de version | `fastlane/metadata/android/<langue>/changelogs/default.txt` |
| Icône 512 × 512 | `fastlane/metadata/android/en-US/images/icon.png` |
| Bannière 1024 × 500 | `fastlane/metadata/android/<langue>/images/featureGraphic.png` |
| Captures d'écran (1080 × 1920) | `fastlane/metadata/android/<langue>/images/phoneScreenshots/1.png` à `4.png` |
| Politique de confidentialité | `PRIVACY.md` (page GitHub) ou `fastlane/privacy-policy.html` (à mettre sur le site) |

## 1. Compiler l'APK et l'AAB

GitHub > **Actions** > **builds** > **Run workflow** > target `android`. Le job produit :

- un **APK release** signé avec la clé actuelle (secret `ANDROID_KEYSTORE_B64`) : il s'installe
  par-dessus les versions déjà installées ;
- un **AAB release** signé avec **la même clé**, à envoyer sur Google Play.

Secrets GitHub (Settings > Secrets and variables > Actions) :

- `ANDROID_KEYSTORE_B64` (déjà en place) : la clé, alias `electrum` ;
- `ANDROID_KEYSTORE_PASSWORD` (facultatif) : son mot de passe, si ce n'est pas `unsafepassword` ;
- `PLAY_SERVICE_ACCOUNT_JSON` (facultatif, étape 9) : envoi automatique sur Play.

Gardez une copie du fichier de clé hors de GitHub : sans elle, plus aucune mise à jour possible.

## 2. Créer l'application

Play Console > **Créer une application** :

- Nom : `Krypton Wallet` ; langue par défaut : Français (ou Anglais) ;
- Type : **Application** ; **Gratuite** ;
- Cocher les déclarations (règles du programme, lois export américaines).

Le nom de paquet `org.krypton.KryptonWallet` est fixé par le premier AAB envoyé et ne pourra plus changer.

## 3. Garder la même clé (signature de l'application)

Google Play signe les applications avec une « clé de signature d'application ». Pour que l'app
de Google Play et l'APK de GitHub soient signés **par la même clé** (et se mettent à jour l'un
l'autre), il faut donner votre clé actuelle à Google **avant le premier envoi** :

1. Tests > Test interne > **Créer une version**.
2. Section *Signature de l'application* > **Choisir une clé de signature** >
   **Utiliser une clé existante** > *Exporter et importer une clé depuis un keystore Java*.
3. Télécharger l'outil `pepk.jar` proposé, puis sur votre ordinateur (Java requis) :

   ```bash
   java -jar pepk.jar --keystore=android_debug.keystore --alias=electrum --output=krypton_key.zip --include-cert --rsa-aes-encryption --encryption-key-path=encryption_public_key.pem
   ```

   (`android_debug.keystore` = le fichier décodé du secret : `base64 -d` du contenu de `ANDROID_KEYSTORE_B64`.)
4. Importer `krypton_key.zip`. La clé d'importation (upload key) est alors la même clé :
   l'AAB du CI est accepté tel quel.

Si vous laissez Google générer sa propre clé à la place, l'app Play et l'APK GitHub auront des
signatures différentes : il faudra désinstaller l'une pour installer l'autre (après avoir noté
la phrase de récupération).

## 4. Premier envoi (à la main)

Dans la version de test interne créée à l'étape 3 : téléverser le `.aab`, coller les notes de
version (`changelogs/default.txt`), enregistrer, puis **Examiner la version** > **Déployer**.
Ajouter vos testeurs (liste d'e-mails) dans l'onglet *Testeurs*.

## 5. Fiche du Play Store

Croissance > **Fiche principale du Play Store** :

- Nom, description courte, description complète : copier les fichiers `fastlane/metadata/android/fr-FR/…`.
- Icône, bannière, captures : les fichiers du tableau ci-dessus.
- Ajouter les traductions (Gérer les traductions > Ajouter vos propres traductions) :
  `en-US`, `es-ES`, `zh-CN`, avec les fichiers des dossiers correspondants
  (chaque langue a sa bannière et ses captures).

Paramètres de la fiche (Configuration de la fiche Play Store) :

- Catégorie : **Finance** ; tags : Portefeuille, Cryptomonnaie ;
- E-mail de contact : une adresse que vous consultez (obligatoire, affichée publiquement) ;
- Site web : `https://krypton-explorer.org`.

## 6. Contenu de l'application (Règles > Contenu de l'application)

### Règles de confidentialité
URL publique de la politique, au choix :

- `https://github.com/Kryptonproject-crypto/electrum-krypton/blob/master/PRIVACY.md`
  (valable une fois la branche fusionnée dans `master`) ;
- ou mettre `fastlane/privacy-policy.html` sur le site, par exemple
  `https://krypton-explorer.org/privacy` (recommandé : page plus propre).

### Accès à l'application
**Toutes les fonctionnalités sont disponibles sans restriction d'accès** (pas de compte).

### Annonces
**Non**, l'application ne contient pas d'annonces.

### Classification du contenu
Questionnaire IARC : e-mail de contact, catégorie **« Toutes les autres applications »**
(ni jeu, ni réseau social). Répondre **Non** à toutes les questions (violence, sexualité,
langage, substances, jeux d'argent, interactions entre utilisateurs, partage de position,
achats numériques). Résultat attendu : PEGI 3 / Tout public.

Note : envoyer et recevoir une cryptomonnaie n'est pas un jeu d'argent ni un « achat de biens
numériques » au sens du questionnaire.

### Public cible
Tranche d'âge : **18 ans et plus** uniquement. L'app n'est pas destinée aux enfants.

### Sécurité des données
- *Votre application collecte-t-elle ou partage-t-elle des données utilisateur ?* **Oui**
  (les adresses du portefeuille sont envoyées au serveur pour trouver les transactions).
- *Toutes les données sont-elles chiffrées en transit ?* **Non** tant que le serveur est
  utilisé en TCP 50001 (non chiffré). Activer le SSL sur le serveur (port 50002) permettrait
  de répondre Oui, voir la note plus bas.
- *Les utilisateurs peuvent-ils demander la suppression de leurs données ?* Pas de compte :
  indiquer qu'aucune donnée n'est associée à un compte (aucun identifiant n'est conservé).
- Types de données : **Informations financières > Autres informations financières**
  (adresses et transactions du portefeuille) :
  - Collectées : **Oui** ; Partagées : **Non** ;
  - Traitées de manière éphémère : **Oui** si le serveur ne conserve pas de journaux des
    adresses demandées (à vérifier sur votre serveur, sinon **Non**) ;
  - Obligatoire (l'app ne fonctionne pas sans) ;
  - Finalité : **Fonctionnement de l'application**.
- Aucun autre type : pas de nom, e-mail, position, contacts, photos (la caméra ne garde
  aucune image), identifiants d'appareil, ni données d'utilisation.

### Fonctionnalités financières
Déclarer : **Cryptomonnaie > Portefeuille logiciel non custodial** (« software wallet »).
Ne cocher ni plateforme d'échange, ni portefeuille custodial, ni prêts, ni paiements.
L'app ne détient jamais les fonds ni les clés des utilisateurs.

### Autres déclarations
Application gouvernementale : Non. Application d'actualités : Non. Santé : Non.
Identifiant publicitaire : **Non** (l'app ne l'utilise pas).

## 7. Test fermé obligatoire (comptes personnels)

Pour un compte développeur **personnel créé après novembre 2023**, Google exige avant la
production un **test fermé** avec au moins **12 testeurs** inscrits pendant **14 jours** de
suite. Tests > Test fermé > créer une piste, ajouter les e-mails des testeurs, envoyer l'AAB,
partager le lien d'inscription. Ensuite : Tableau de bord > **Demander l'accès à la production**.

## 8. Production

Production > Créer une version > réutiliser l'AAB déjà testé > Déployer. Le premier examen
de Google prend en général quelques jours.

## 9. (Facultatif) Envoi automatique depuis GitHub

1. Google Cloud Console : créer un projet, activer **Google Play Android Developer API**,
   créer un **compte de service**, puis une **clé JSON**.
2. Play Console > **Utilisateurs et autorisations** > Inviter l'adresse e-mail du compte de
   service, avec accès à l'app Krypton Wallet : *Publier dans les canaux de test* (et
   *Publier en production* si voulu).
3. GitHub > Settings > Secrets > Actions : secret `PLAY_SERVICE_ACCOUNT_JSON` = contenu du fichier JSON.
4. Actions > builds > Run workflow > `play_track` = `internal` (ou `alpha`, `beta`, `production`).

Le workflow envoie l'AAB et crée une version **brouillon** sur ce canal, avec les notes de
version des 4 langues ; il reste à cliquer sur *Déployer* dans la Play Console. Le premier AAB
doit avoir été envoyé à la main (étape 4).

## Notes

- **Version** : chaque envoi doit avoir un `versionCode` plus grand. Il vient de
  `KRYPTON_WALLET_VERSION` dans `electrum/version.py` (1.3.0 → 50103003) : augmentez la
  version à chaque publication.
- **Niveau d'API** : l'app cible Android 16 (API 36), le minimum demandé par Google Play
  pour les nouvelles apps et les mises à jour depuis le 31 août 2026.
- **Architecture** : l'AAB contient arm64-v8a (tous les téléphones Android 64 bits récents).
- **Chiffrement** : le serveur `electrum.krypton-explorer.org` est utilisé en TCP 50001 non
  chiffré. Ajouter le SSL (port 50002, certificat Let's Encrypt) sur le serveur ElectrumX
  améliorerait la confidentialité et la fiche « Sécurité des données ».
