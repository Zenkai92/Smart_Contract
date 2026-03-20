# TP 3 Smart Contract — Documentation

## 1. Présentation du projet

Dans ce projet, j'ai développé un smart contract sur la blockchain Ethereum.

Ce contrat permet de gérer un système de vote pour des élections présidentielles françaises.
Trois candidats sont proposés : Léon Blum, Jacques Chirac et François Mitterrand.
Un système de sécurité empêche le spam grâce à un cooldown de trois minutes entre chaque vote.

Chaque vote est enregistré via un event `Voted`, ce qui permet au frontend de suivre les actions en temps réel.

---

## 2. Technologies utilisées

- écriture du smart contract : Solidity 0.8.20
- compilation et déploiement : Hardhat
- blockchain locale pour les tests : Ganache
- gestion des comptes et signatures : MetaMask
- interaction avec le contrat : Ethers.js v6
- accès réseau public : Alchemy (Sepolia)
- interface utilisateur : React + Vite

---

## 3. Fonctionnement du smart contract

### Variables d'état

- `owner` : adresse du propriétaire du contrat (définie au déploiement)
- `candidatesCount` : nombre total de candidats
- `candidates` : mapping associant un index à un candidat (nom + nombre de votes)
- `dernierVote` : mapping enregistrant le timestamp du dernier vote pour chaque adresse

---

### Fonctions

#### Fonctions de lecture (`view`)

- `getCandidatesCount()`
  → retourne le nombre total de candidats

- `getCandidate(uint256 index)`
  → retourne le nom et le nombre de votes d'un candidat

- `getTimeUntilNextVote(address voter)`
  → retourne le nombre de secondes restantes avant que l'adresse puisse voter à nouveau

---

#### Fonction d'écriture

- `vote(uint256 candidateIndex)`
  → enregistre un vote pour le candidat sélectionné

---

### Event

- `Voted(address indexed voter, uint256 indexed candidateIndex)`
  → déclenché à chaque vote pour tracer les interactions on-chain

---

### Sécurité (`require`)

Le contrat vérifie plusieurs conditions :

- l'index du candidat doit être valide (inférieur à `candidatesCount`)
- un utilisateur doit attendre 3 minutes entre deux votes (`block.timestamp`)

Cela garantit la cohérence des données et empêche les abus.

---

## 4. Tests en local

Le contrat a été testé en local avec Ganache.

Étapes réalisées :

- lancement de Ganache (port 8545, chainId 1337)
- déploiement du contrat avec Hardhat sur le réseau Ganache
- utilisation de la console Hardhat pour tester les fonctions

Exemples de tests réalisés dans la console Hardhat :

```js
// Déploiement
const Factory = await ethers.getContractFactory("MonContrat")
const contrat = await Factory.deploy(["Léon Blum", "Jacques Chirac", "François Mitterrand"])
await contrat.waitForDeployment()

// Lecture
await contrat.getCandidatesCount()   // → 3n
await contrat.getCandidate(0)        // → ["Léon Blum", 0n]

// Vote
const tx = await contrat.vote(0)
await tx.wait()

// Vérification du require
await contrat.vote(0)   // → revert "Attendez 3 minutes entre deux votes"
```

---

## 5. Déploiement

### Déploiement local

Le contrat a été déployé sur Ganache pour les tests rapides et l'intégration avec MetaMask.

---

### Déploiement sur Sepolia

Le contrat a ensuite été déployé sur le réseau de test Sepolia via Alchemy.

- Adresse du contrat : `0x1dC5Bc1cC51EB9B84A9345AEa0868EC32dB84D24`
- Lien Etherscan : https://sepolia.etherscan.io/address/0x1dC5Bc1cC51EB9B84A9345AEa0868EC32dB84D24

---

## 6. Connexion avec le frontend

Le frontend communique avec le smart contract grâce à :

- l'ABI générée par Hardhat (`artifacts/contracts/MonContrat.sol/MonContrat.json`)
- l'adresse du contrat déployé sur Sepolia
- la librairie Ethers.js v6

MetaMask est utilisé pour signer les transactions utilisateur. Le frontend écoute l'event `Voted` en temps réel pour mettre à jour les résultats sans recharger la page.

---

## 7. Problèmes rencontrés

Plusieurs difficultés ont été rencontrées :

- incompatibilité entre la version `latest` de `@nomicfoundation/hardhat-toolbox` et Hardhat 2 → résolu en installant le tag `hh2`
- conflit entre CommonJS (`require`) et ESM (`import`) dans `hardhat.config.js` → résolu en supprimant `"type": "module"` du `package.json`
- module `dotenv` manquant → résolu avec `npm install --save-dev dotenv`
- erreur de connexion MetaMask (`execution reverted`) due à un ABI obsolète → résolu en régénérant l'ABI après chaque recompilation
- réseau Ganache non reconnu par MetaMask → résolu en ajoutant manuellement le réseau (chainId 1337, RPC `http://127.0.0.1:8545`)

---

## 8. Conclusion

Ce projet m'a permis de comprendre :

- le fonctionnement des smart contracts Solidity (variables d'état, events, require, mappings)
- le cycle complet de développement : écriture → compilation → test local → déploiement public
- l'interaction entre un frontend React et un contrat déployé sur Ethereum
- l'utilisation d'outils essentiels : Hardhat, Ganache, Alchemy, MetaMask, Ethers.js