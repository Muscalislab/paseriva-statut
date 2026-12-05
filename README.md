# paseriva-statut

Surveillance extérieure des services publics Paseriva, exécutée par GitHub Actions toutes les 15 minutes (délai réel variable selon la charge de GitHub).

- `urls.txt` : URL publiques et code HTTP attendu.
- `check.sh` : contrôle HTTP et expiration TLS (échec sous 14 jours).
- En cas d'échec, une issue `alerte` est ouverte (ou complétée) et l'exécution échoue. L'issue mentionne le propriétaire : GitHub lui envoie un e-mail à l'adresse principale de son compte (réglages Notifications : « Participating, @mentions » et « Actions » cochés en e-mail). Au retour à la normale, l'issue est close.
- Test de l'alerte : onglet Actions, workflow `statut`, « Run workflow » avec `simuler_panne`.

Aucun secret, aucune donnée client : seulement des URL déjà publiques.
