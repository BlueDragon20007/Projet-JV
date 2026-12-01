# Operation Mindflea

**Créateur :** Liam Doyon

---

## Introduction

Vous incarnez un parasite déterminé à éradiquer l'humanité de la surface de la Terre. Vous y parviendrez en manipulant l'esprit de ces simples primates à votre guise. Votre objectif ultime: prendre le contrôle du président et déclencher une guerre nucléaire.

---

## Image d’aperçu

![Image](preview.png)

---

## Concepts utilisés

- Système d'interaction et possession
- Machine à états et panique des PNJ
- Génération procédurale (non documenté)

---

### 1- Système d'interaction et possession

**Description :**

Tout le jeu repose sur deux petits composants réutilisables : InteractorComponent, porté par le parasite, et InteractableComponent, posé sur tout ce qui peut être utilisé : hôtes, portes, etc. Ils ne se connaissent pas : ils communiquent uniquement par signaux. À chaque image, l'Interactor cherche l'interactable le plus proche dans un rayon donné (groupe interactable) et affiche E dessus, seulement sur celui-là. Quand le joueur appuie sur E, l'Interactor émet son signal et la cible reçoit l'interacteur en argument. Si la cible est un hôte, le parasite le possède : il se cache, désactive sa collision et suit la position de l'hôte, qui lui passe dans l'état Possédé. Avec Q, le parasite quitte l'hôte et réapparaît à côté. Si la cible est une porte par exemple (ChangeSceneInteractable), elle a une scène de destination et un rôle requis (optionnel) : si un rôle est exigé, l'hôte doit avoir ce rôle (par exemple civilian, guard, president). C'est ce filtre qui fait les énigmes du jeu : chaque épreuve peut exiger un rôle précis.

![Image](interactable_rock.png)

**Source de l'information :**

- [Signaux - Documentation Godot](https://docs.godotengine.org/en/4.7/getting_started/step_by_step/signals.html)

### 2- Machine à états et panique des PNJ

**Description :**

Chaque hôte est contrôlé par une machine à états finis : un nœud StateMachine avec un script par état, qui héritent tous de HostBaseState et ne communiquent que par le signal Transitioned. Les états sont Repos, Marche, Fuite et Possédé, le garde y ajoute Tir. Au-dessus de la machine, chaque PNJ a sa propre jauge de panique, avec un seuil tiré au hasard entre 80 et 120. Voir le parasite fait monter la jauge de 80 par seconde. Au calme, elle redescend de 15 par seconde. Quand la jauge atteint son seuil, le PNJ fuit à deux fois sa vitesse (qui est tiré au hasard entre 25 et 35). Un cri ajoute 30 de panique à tous les PNJ dans un rayon de 250, qui peuvent fuir à leur tour après un court délai, la panique se propage comme une contagion. Un PNJ en fuite qui s'éloigne de 300 de la menace, ou qui heurte un mur, se calme et sa jauge retombe à 0. Ce système transforme une simple foule en système réactif. Quand le parasite est repéré, la panique se propage de civil en civil et la foule s'enfuit. Devant le garde fixe qui bloque l'entrée de la Maison Blanche, la solution n'est pas la panique : il faut posséder un hôte avec le rôle garde, que ce garde ne tire pas.

![Image](state_machine.png)

**Source de l'information :**

- [Machine à état - Documentation Nico](https://www.nicolasbourre.com/0sw_notes_cours/c08_fsm/)
