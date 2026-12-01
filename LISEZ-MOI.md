# Portefaix

*Videz la maison avant l'aube. Ne réveillez pas ce qui y dort.*

Un prototype en Godot 4.3, en 3D, à la première personne, pour 1 à 6 joueurs. Chaque nuit a sa maison, inventée et meublée comme une vraie ; on la vide avec des bras élastiques, qui s'arrachent si l'on tire trop. Il se joue au clavier et à la souris, ou au doigt, et dans un navigateur (seul). Des déménageurs de nuit vident une maison hantée : il faut charger pour un quota d'euros dans la zone du camion avant 6 h. Les meubles sont lourds et fragiles, la chose qui dort au fond de la maison entend tout, et le public du stream vote les sabotages.

C'est un prototype : il sert à savoir si la boucle de jeu est drôle. Tout y est fait de boîtes et de sons fabriqués par le code ; il n'y a aucun fichier d'image ni de son. Seules deux fontes libres (`polices/`, sous SIL Open Font License, avec leur licence) habillent les écrans : IM Fell English pour les titres, Alegreya Sans pour le reste, les mêmes que le portail et Lisière.

**Jouer tout de suite** : https://stonevalleyoff-ai.github.io/Portefaix/ (une fois GitHub Pages allumé sur ce dépôt : Settings › Pages › Source : GitHub Actions).

## L'application

Le jeu est une application web installable (PWA). Depuis la page du jeu :
- **sur Android** (Chrome) : le menu ⋮ › « Installer l'application » (ou « Ajouter à l'écran d'accueil ») ;
- **sur iPhone et iPad** (Safari) : le bouton Partager › « Sur l'écran d'accueil » ;
- **sur un ordinateur** (Chrome, Edge) : l'icône d'installation dans la barre d'adresse.

Installée, elle s'ouvre en plein écran, couchée, sans barre de navigateur. Le jeu entier (35 Mo) est gardé sur l'appareil à la première visite : ensuite il se lance **sans réseau**, pour jouer seul. Se connecter, le salon en ligne et le chat de Twitch demandent le réseau. Une nouvelle version est prise en arrière-plan à une visite, et servie à la suivante.

## Jouer

Dans un navigateur : l'adresse ci-dessus. Pour la version de bureau, il faut [Godot 4.3](https://godotengine.org/download/archive/4.3-stable/) (la version standard) : ouvrir `project.godot`, puis F5. Ou, sous Linux :

```
outils/godot.sh --path .
```

- **Le menu** (`scripts/interface.gd`, son allure : `scripts/charte.gd`) : à gauche, le titre et ses entrées — jouer seul, jouer à plusieurs, le lieu, la boutique, les réglages, **le retour au portail** StoneValley, quitter (la version de bureau) ; en haut à droite, qui l'on est et sa caisse ; à droite, un volet qui s'ouvre pour jouer à plusieurs (en ligne avec un salon et son code ; en réseau local) ou régler (son pseudo, le chat de Twitch, le micro, les commandes). Derrière (`scripts/decor_menu.gd`), le manoir la nuit, peint par le code : la lune, les nuages, les fenêtres qui vacillent, une silhouette à la fenêtre de la tour, la grille, les tombes, le camion phares allumés, la brume, un éclair de loin en loin. Les pages du compte, du salon et de la boutique sont des cartes de verre sombre posées sur ce décor.
- **La pause** : Échap (dans un navigateur, la souris qui se libère suffit ; au doigt, ❚❚ en haut à droite). Seul, le monde s'arrête : l'horloge, la chose, le chat. À plusieurs, rien ne s'arrête (les autres portent, la chose rôde), mais on ne bouge plus ; l'hôte qui quitte la nuit la finit pour tous. On y reprend (Échap encore, ou « Reprendre »), on y relit les commandes, on y quitte la nuit.
- **Pour regarder un écran** : `--montrer=plusieurs|reglages|connexion|boutique|pause` au lancement l'ouvre tout de suite (avec `--hors-ligne`, sans page de connexion).
- **Dans un navigateur** : on y joue seul, ou en ligne avec un salon ; un navigateur ne peut pas héberger en réseau local. Le micro y est éteint au départ ; la case du menu le rallume, si le navigateur l'accorde.
- **Connecté au portail, connecté ici** : dans un navigateur (et dans l'application installée), la session est celle du [portail](https://stonevalleyoff-ai.github.io/) et des autres jeux du site, gardée sous une même clé du navigateur (`stonevalley:session`). Qui est connecté au portail arrive ici connecté, sans page de connexion ; se connecter ici connecte au portail ; se déconnecter déconnecte partout sur l'appareil. La version de bureau garde sa propre connexion (`user://compte.json`).
- **Le compte** : le jeu s'ouvre sur une page de connexion. On s'y connecte avec son **compte Stone Valley** (le même e-mail, le même mot de passe : les comptes du projet Supabase « Vallée de pierre »), ou l'on joue sans compte. Connecté, on se choisit un pseudo, que les autres voient au salon et au-dessus de sa tête ; sans pseudo choisi ici, c'est celui de sa sauvegarde Stone Valley. On reste connecté d'une fois sur l'autre.
  - **Créer un compte** : un pseudo, un e-mail, un mot de passe (six caractères au moins). Le service envoie un e-mail de confirmation ; son lien ramène au jeu, connecté. C'est un compte Stone Valley comme un autre.
  - **Mot de passe oublié ?** : on donne son e-mail, on reçoit un lien ; il ramène au jeu, sur la page « Nouveau mot de passe ».
- **Jouer seul** : on est son propre hôte. Le piano et l'armoire ne se soulèvent pas seul ; le quota en tient compte.
- **En ligne, avec un salon et son code** (dans un navigateur, connecté à son compte) : l'un clique « Ouvrir un salon en ligne » ; le jeu lui donne un **code de cinq lettres ou chiffres**. Les autres le tapent dans « le code d'un salon » et entrent. Le salon dit qui est là et qui est déjà relié ; l'hôte lance la nuit. De 2 à 6 porteurs ; on n'entre pas dans une nuit commencée. Rien à ouvrir sur sa box.
- **À plusieurs en réseau local** (la version de bureau) : l'un clique « Héberger », puis « Commencer la nuit » quand tout le monde est au salon. Les autres tapent son adresse et « Rejoindre ». Sur le même réseau local, c'est l'adresse que le salon affiche. Par Internet, l'hôte doit ouvrir le port **24680 en UDP** sur sa box, ou tout le monde passe par un réseau privé (Tailscale, ZeroTier, Hamachi). On n'entre pas dans une nuit commencée.
- **Avec son chat Twitch** : l'hôte tape le nom de sa chaîne dans le menu. Le jeu lit le chat en lecture seule, sans compte ni mot de passe. Sans chaîne, des spectateurs de paille votent au hasard.

| | |
| --- | --- |
| marcher | ZQSD (ou WASD : ce sont les touches physiques), ou les flèches |
| courir (bruyant) | Maj |
| s'accroupir (discret, et moins visible) | Ctrl |
| sauter | Espace |
| prendre, poser, klaxonner | E, ou le clic gauche |
| lancer ce qu'on tient | le clic droit |
| la torche | F |
| crier (pour qui n'a pas de micro) | V |
| la pause | Échap (au doigt : ❚❚, en haut à droite) |

**Au doigt** (un téléphone tenu à l'horizontale, une tablette) : le pouce gauche marche, avec un joystick qui naît où il se pose, dans la moitié gauche de l'écran. Le pouce droit regarde, en glissant, et presse les boutons : **Agir** (prendre, poser, klaxonner ; mort, pousser), **Lancer**, **Saut**, **Courir** et **Bas** (s'accroupir), qui restent enfoncés jusqu'à ce qu'on les retouche, **Torche** et **Crier** en haut à gauche. Le jeu passe au doigt tout seul sur un écran tactile, ou au premier toucher.

## Les règles

- **La maison** : inventée à chaque nuit, d'après une graine que tous les joueurs partagent. Un couloir en travers, une entrée qui donne sur la cour, et de six à onze pièces de tailles inégales, certaines en enfilade. Chaque pièce ouvre sur le couloir ou sur une voisine, souvent les deux : il y a des portes partout, et plus d'un chemin pour fuir. Le fantôme dort dans la pièce la plus loin de l'entrée.
- **Les pièces** ont chacune leur métier et sont meublées en conséquence : au salon, le canapé dos au mur, la télé en face sur son meuble, la table basse entre les deux sur son tapis, une bibliothèque, un piano si la place y est ; dans les chambres, le lit la tête au mur, ses tables de nuit, une lampe dessus, l'armoire, la commode et sa boîte à bijoux ; à la salle à manger, la table et ses chaises, le buffet ; à la cuisine, le plan de travail, la cuisinière, le frigo ; au bureau, le bureau, son ordinateur, ses bibliothèques ; à la salle de bain, la baignoire, le lavabo, la machine à laver. Les tableaux et les miroirs sont accrochés aux murs, et y tiennent tant qu'on ne les prend pas. De 70 à 130 objets à emporter, de 35 sortes (61 avec les trésors des maisons bonus) ; la baignoire, le lavabo, le plan de travail et les tapis tiennent à la maison.
- **Trois niveaux** : chaque maison a un rez-de-chaussée, un **étage** (des chambres, la salle de bain, un bureau) et un **sous-sol** (la buanderie, la chaufferie, des débarras ; sous la moitié arrière de la maison seulement). Au bout du couloir, côté est, la cage d'escalier : deux volées de deux mètres de large, côte à côte ; celle du nord monte, celle du sud descend. Un canapé y passe, à plusieurs ; un meuble lâché sur les marches glisse jusqu'en bas (et s'abîme). Chaque niveau a ses lampes, qui n'éclairent que lui. Le fantôme prend l'escalier, entend à travers les planchers, mais ne voit pas au travers. Ce qui est à l'étage ou au sous-sol ne compte que pour un tiers dans le quota (`PART_ETAGES`) : le rez-de-chaussée suffit presque, le reste est pour qui ose.
- **Le bunker** : le second lieu, qu'on choisit au menu (« Lieu : … — changer » ; ou `--lieu=bunker`, ou `?lieu=bunker` dans l'adresse). Un blockhaus en surface (le sas, le poste de garde, un vestiaire), puis trois niveaux sous terre : la vie (dortoirs, réfectoire, salle de contrôle, infirmerie), les machines (un **hall à double hauteur**, des réserves, l'armurerie, le dépôt de déchets), le fond (le **réacteur**, les citernes). Chaque niveau a son long couloir ; au bout, une grande cage d'escalier à volées alternées, une coursive entre elles, des garde-corps. Au-dessus du hall, au niveau de la vie, il n'y a que le vide et une **passerelle en caillebotis** qui le traverse jusqu'à une plate-forme. Tout est de béton, sous des **néons** dont un tiers grésille, et des feux rouges tournent dans la cage.
  - **Trois créatures**, une par niveau enterré, aux yeux verts : chacune rôde dans tout le bunker, et rentre à sa tanière. Tous les bruits les concernent toutes.
  - **Les radiations** : le dépôt de déchets et le réacteur luisent en vert. Dedans (et à deux mètres autour), la **dose** monte : pleine en 16 secondes d'une traite, on en meurt ; dehors, elle retombe en une minute. Un compteur crépite, l'écran verdit, la dose s'affiche. C'est là que sont les objets les plus chers (barres d'uranium à 2 500 €, caisses plombées). La boutique vend une combinaison (1 200 €) qui divise la dose par deux et demi.
  - Dans le quota, la surface et le premier sous-sol comptent en entier, les deux niveaux du fond pour un tiers.
- **Le musée** (niveau 3) : le troisième lieu (`--lieu=musee`, `?lieu=musee`, ou au menu). Un rez-de-chaussée (le hall d'entrée et son comptoir, le **grand hall** au fond, des galeries de peinture, la salle égyptienne et son sarcophage, les sculptures, la salle d'armes, les minéraux, la boutique), un étage (galeries, salle des joyaux, horlogerie, salle des cartes, salle d'Orient) et un sous-sol (réserves, atelier de restauration, salle des coffres, archives). Le grand hall monte sur deux niveaux : un squelette de dinosaure au milieu, sur son estrade ; à l'étage, une galerie en fait le tour et une passerelle le traverse. Des murs tendus de rouge en bas, de vert à l'étage, des sols de marbre en damier ou de parquet, une façade à colonnes et fronton. Vingt œuvres nouvelles : couronne (6 000 €), masque funéraire en or (4 000 €), sarcophage (3 000 €, à plusieurs), statue de marbre, sceptre, météorite, crâne fossile, pendule dorée, globe, épée, bouclier, estampes, amphores… Un fantôme dort aux réserves. Contrat : 1 500 € seul, prime de 40 %.
  - **La Sentinelle**, la nouvelle créature (`scripts/sentinelle.gd`) : une statue de pierre voilée, aux orbites vides, une par niveau. Elle **ne bouge que lorsque personne ne la regarde** : qu'un seul porteur l'ait dans son champ de vision, sans rien entre eux, **et dans la lumière** (une veilleuse allumée près d'elle, sa torche braquée dessus, ou à moins de 2,5 m), et elle se fige. Qu'il se détourne, qu'une veilleuse grésille (une sur quatre), que le chat coupe le courant, et elle avance à 3,8 m/s : plus vite qu'on ne marche, moins vite qu'on ne court (mais courir s'entend, et le fantôme écoute). Elle n'entend rien et ne crie pas ; on l'entend racler la pierre. Chaque fois qu'on la revoit, elle a changé de pose (quatre). Elle ne poursuit qu'un porteur de son niveau, à moins de 16 m, et ne sort pas. Son toucher : la peur bleue (ou la mort), puis elle reste figée six secondes. Tout se règle dans `scripts/regles.gd` (`SENTINELLE_*`).
- **Le manoir** : le décor de la bêta. Des textures fabriquées dans le code (`scripts/boites.gd`), petites et à gros points nets, plaquées d'après la place des faces dans le monde : aux murs un lambris sombre, sa cimaise, un papier peint à rayures et une corniche ; du parquet à lames, du carrelage de pierre à la cuisine et à la salle de bain, des moellons au sous-sol, un grain léger sur les meubles. Dehors : une façade de pierre et ses fenêtres à croisillons (certaines éclairées, d'autres condamnées), un toit d'ardoise et ses cheminées, un porche, une grille, des arbres morts, des tombes, la lune. Dedans : un long tapis rouge dans les couloirs, des lampes qui vacillent.
- **Le camion** : une grande caisse ouverte vers la porte du manoir, où l'on monte par une rampe. La zone de chargement est **dans la caisse** (un liseré jaune en fait le tour) : ce qui compte est ce qui est posé sur son plancher. La cabine est au bout : c'est elle qu'on touche pour klaxonner, pas les parois de la caisse.
- **La peur bleue** : le premier coup du fantôme ne tue pas, il terrifie. La vue tremble, se dédouble et bleuit, on ne marche plus qu'à 60 % de sa vitesse, et le coup suivant tue. Cela ne passe pas tout seul : il faut revenir au camion (dedans, ou à moins de 2,5 m) et y rester 3 secondes.
- **Bloquer le fantôme a un prix** : un meuble lourd l'arrête toujours, et une barricade le tient dehors. Tant qu'il bute au même endroit, sa colère monte : on a **15 secondes** (`CHOSE_PATIENCE`). À 10, on l'entend s'énerver et l'écran le dit. À 15, il lâche une **onde de choc** : tout ce qui est à moins de 6 m est soufflé (les meubles volent et s'abîment, ceux qui les tenaient les lâchent), les porteurs sont repoussés et pris d'une peur bleue (elle ne tue pas, même celui qui l'avait déjà) ; puis pendant deux secondes et demie plus rien ne l'arrête. S'il s'éloigne de trois mètres, ou cesse de buter six secondes, sa colère retombe. Il ne sort jamais de la maison, même tiré ou poussé par un meuble : il se retrouve derrière le seuil.
- **Se baisser, vraiment** : accroupi, le corps du porteur ne fait plus qu'un mètre de haut (1,75 m debout). Monté sur un meuble bas (en sautant, baissé), il passe sous le linteau d'une porte ; il ne se relève pas tant qu'il a quelque chose au-dessus de la tête. **Les petits objets** (moins de 12 kg : un carton, une chaise, un vase) n'arrêtent plus le porteur : il marche dedans, ils s'écartent.
- **La torche** : le fantôme n'y voit presque pas, mais une lumière, si. Torche allumée, il voit un porteur à 11 m devant lui au lieu de 4,5 (accroupi : 5,6 m) ; et si le faisceau lui tombe dessus à moins de 12 m, il le sent même de dos et se retourne. Éteinte (F), on redevient une ombre, dans le noir. L'écran dit quand c'est la torche qui l'a attiré. Endormi, elle ne le réveille pas.
- **Le screamer** : chaque fois que le fantôme attrape un porteur (la peur bleue, la mort, ou le coup qu'encaisse la trousse de secours), sa face lui saute au visage et hurle, moins d'une seconde. Seul celui qui est attrapé le voit.
- **L'ouïe du fantôme** (`CHOSE_OUIE`, 1,5) : tout bruit lui parvient de moitié plus loin qu'il ne porte. Des pas : 6 m au lieu de 4 ; une course : 16,5 m ; un saut : 9 m. Endormi, un bruit de 10 m le réveille (une course, un meuble qui tombe), plus seulement de 15.
- **Jouer en ligne, ce qu'il faut** : **un compte par joueur** (le même compte dans deux onglets ne fait pas deux joueurs : le salon le dit et refuse) ; l'hôte ouvre un salon et donne son code, les autres le tapent. Les navigateurs se relient ensuite **directement** l'un à l'autre (WebRTC, avec un serveur STUN public pour se trouver). L'hôte ne peut pas lancer la nuit tant qu'un joueur entré au salon n'est pas relié (son nom s'affiche alors sans « en route… ») ; il doit garder le jeu à l'écran pendant ce temps, car un onglet en arrière-plan ne répond plus. Si la nuit part quand même sans lui, l'invité est renvoyé au menu avec l'explication. Il n'y a pas de relais (TURN) : si le réseau de l'un des joueurs refuse les liaisons directes (4G/5G, réseau d'entreprise ou d'école, VPN), elle n'aboutit pas ; le salon le dit au bout de 25 secondes. Un relais demanderait un service tiers, avec une clé à garder hors du code.
- **Les mises à jour** : l'application garde le jeu sur l'appareil. Quand une nouvelle version est publiée, un rechargement de la page suffit : elle prend la place de l'ancienne tout de suite, et la page se recharge d'elle-même une fois pour la jouer (avant, l'ancienne restait tant qu'un onglet du jeu était ouvert). La version jouée est écrite en petit en bas à droite de l'écran (la date de sa construction et son commit).
- **Les boîtes sont fondues** (`scripts/boites.gd`) : tout le jeu est fait de boîtes, et une par maillage, une grande maison en mettait plus de mille à l'écran ; dans un navigateur, passé ce nombre (vers 985), plus rien de la scène ne se dessinait. Un meuble est donc un seul maillage, le décor un maillage par carré de six mètres et par niveau, les couleurs portées par les sommets : 280 à 340 maillages au lieu de 870 à 1 140. Seules les lampes du niveau où l'on est sont allumées. `?graine=1234` au bout de l'adresse rejoue une maison précise.
- **Les objets précieux cachés** : six par manoir, sept par bunker (`CACHES`), un par pièce au plus, à tous les niveaux. Deux sortes de cachettes : le dessus d'un meuble haut (armoire, bibliothèque, casier, frigo : il faut lever les yeux) et un coin de pièce resté libre, par terre. Petits, légers, très chers : une montre en or (800 €), un écrin de médailles, une bourse de pièces d'or, un collier de perles, une liasse de billets, des plans secrets, une statuette de jade, un œuf d'orfèvre (3 500 €, fragile), un diamant (5 000 €). Ils sont en plus du quota. La nuit s'ouvre en disant combien il y en a ; le premier qui en prend un l'a trouvé, et tout le monde le sait.
- **La maison bonus** : une nuit sur quatre (`CHANCE_BONUS`), deux ou trois pièces ne sont pas ce qu'on attendait, et l'écran l'annonce au départ. Six pièces possibles : **la cave au rituel** (un pentagramme au sol, des bougies noires, un autel, une statue de bouc, un calice d'or, et un grimoire à 1 200 € — le prendre réveille le fantôme et l'appelle, d'où qu'il soit), **le garage** (une moto à 2 500 €, qui roule : elle se pousse seul ; un vélo, des pneus, des outils), **la chambre forte** (un coffre-fort à 5 000 € pour deux porteurs au moins, des lingots, des armures, des tableaux de maître, et un vase Ming à 3 000 € posé sur un socle, qui casse comme un vase), **la salle d'arcade** (bornes, flipper, baby-foot, juke-box), **le cercle des nains** (des nains de jardin qui regardent tous celui du milieu, en or) et **la salle du trône** (des toilettes en or massif à 4 000 € sous leur dais, des chandeliers, du papier doré). Ces trésors sont **en plus** : ils ne gonflent pas le quota, mais comptent une fois posés dans la zone. Pour en voir une à coup sûr : `--bonus=cave,garage` au lancement, ou `?bonus=cave,garage` au bout de l'adresse de la page (`?bonus=oui` : n'importe laquelle).
- **Le contrat** : ce que l'agence demande de charger. Il se règle sur le **lieu** et le **nombre de porteurs**, pas sur la taille de la maison : seul, 2 000 € au manoir, 1 600 € au bunker (plus dur : trois créatures, des radiations) ; chaque porteur de plus ajoute les trois quarts (à deux : 3 500 € au manoir ; à quatre : 6 500 €), sans jamais dépasser 40 % de ce qu'il y a à prendre (`CONTRAT`, `CONTRAT_JOUEUR`, `CONTRAT_MAX`). Rempli, l'agence ajoute une **prime** : 10 % du contrat au manoir, 30 % au bunker. Pour repère, seul et en jouant parfaitement, on charge environ 5 000 € au manoir et 4 500 € au bunker en une nuit. Ce qui compte est ce qui est **posé** dans la caisse du camion, à sa valeur du moment.
- **Les bras** sont élastiques. Les deux mains s'accrochent à ce qu'on prend, une de chaque côté, et le meuble tourne avec son porteur. Quand on s'éloigne de ce qu'on tient (un canapé coincé dans une porte, un meuble trop lourd qu'on traîne), les bras s'étirent, s'affinent et rougissent ; passé 2,1 m, ils rappellent leur porteur en arrière. À 3,3 m, **un bras s'arrache** : il reste pendu au meuble, et l'on tient encore de l'autre, deux fois moins fort. S'il s'arrache aussi, tout tombe. Un bras repousse en 8 secondes ; sans bras, on ne prend rien.
- **Porter** : chaque porteur donne une force limitée, la moitié par bras. Seul, à deux bras, on soulève jusqu'à 45 kg ; à deux, 90 ; à trois, 135. Ce qui pèse plus se traîne. Ce qu'on porte ralentit.
- **La casse** : un choc coûte à un meuble une part de sa valeur, selon sa fragilité. Un vase perd presque tout, un canapé presque rien.
- **Le bruit** : les pas, la course, les cris, les chocs et le **vrai micro** du joueur ont une portée en mètres. La jauge en bas à gauche la montre.
- **Le fantôme** dort une minute dans la pièce la plus loin de l'entrée, puis rôde. C'est un grand spectre décharné, drapé de lambeaux, qu'on entend marcher.
  - Il **n'y voit presque pas** : 4,5 m, droit devant lui (moitié moins si l'on est accroupi), et il sent ce qui est à moins de 1,5 m. Un meuble haut entre lui et un porteur suffit à le cacher.
  - Mais il **entend tout** : un bruit qui porte jusqu'à lui, il y va, d'un pas pressé, les bras tendus devant lui, en tâtonnant.
  - Il **marche** quand il rôde, **presse le pas** quand il cherche, **court** quand il chasse : plus vite qu'on ne marche, moins qu'on ne court, pas plus de 10 secondes d'une traite. Il renonce s'il ne voit plus sa proie pendant 2,5 secondes.
  - Il a un corps : **les meubles lourds l'arrêtent** (12 kg et plus), et **il les contourne**. Il tient une carte fine de la maison, où il reporte trois fois par seconde les meubles là où ils sont à cet instant, et refait son chemin autour, y compris de ce qu'on vient de pousser devant lui. Un carton ou un vase ne comptent pas : il passe au travers.
  - Si rien ne passe (un canapé en travers d'un couloir, d'un mur à l'autre ; une armoire dans une porte ; une porte claquée par le chat), il va **au plus près** du bruit, cogne des deux bras contre ce qui l'en sépare, et renonce. On peut donc se barricader.
  - Quand il voit un porteur, il **crie près de deux secondes** avant de s'élancer : c'est le moment de fuir.
  - Il **ne sort pas de la maison** : la cour est sûre.
  - Son **premier coup blesse** sans tuer, puis il rentre à sa tanière. La blessure guérit en 45 secondes ; blessé, le coup suivant tue.
- **Les morts** hantent la maison : ils volent, et poussent les objets de moins de 12 kg. Pour aider, ou non.
- **Le chat** : toutes les 40 secondes, trois sabotages sont proposés. Le public vote `1`, `2` ou `3` pendant 15 secondes, une voix par personne. Les cinq sabotages : couper le courant, claquer une porte, faire du vacarme sur un porteur, griller les torches, mettre les meubles en apesanteur.
- **Tout ce qui fait du bruit**, et que le fantôme entend s'il est dans le rayon (en mètres, à travers murs et planchers) : les pas accroupi (1,5), la marche (4), la course (11), la réception d'un saut (6, plus si l'on tombe de haut), se cogner à un mur ou à un meuble (2,6 par m/s perdu : 9 en marchant, 14 en courant), un cri (17), le vrai micro (jusqu'à 18), un meuble qui heurte quelque chose (de 3 à 22 selon le choc et le poids ; il s'entend dès 0,7 m/s, il ne s'abîme qu'à partir de 2,2), un meuble lourd qu'on traîne (5 + la racine de son poids : 12 pour un canapé), un bras qui s'arrache (9), une porte qui claque (14), le vacarme du chat (26), le klaxon (30), le grimoire (toute la maison). Il n'écoute pas quand il crie, quand il chasse, ni juste après avoir frappé ; endormi, seul un bruit de 15 m et plus le réveille.
- **L'argent** : ce qu'on a chargé est la recette de la nuit (rien, si personne n'est en vie pour conduire le camion). En sortent : la commission de l'agence (20 %), la location du camion et l'essence (310 €), l'assurance (60 € par porteur), les cotisations (20 % de ce qui reste après la commission), la casse de la nuit, une pénalité si le contrat est manqué (30 % de ce qui manque), les obsèques (300 € par mort) ; s'y ajoute la prime si le contrat est rempli ; et, s'il reste quelque chose, l'impôt (15 %). Seul, un contrat de 2 000 € rempli avec 2 400 € chargés laisse environ la moitié. Le reste se partage entre les porteurs et va dans la **caisse** de chacun, gardée sur son appareil (une par compte). L'écran de fin détaille la facture.
- **La dette** : quand la nuit coûte plus qu'elle ne rapporte, la caisse passe sous zéro. Une dette prend 10 % d'intérêts à chaque nuit, ferme la boutique, et passé 5 000 € l'huissier saisit ce qu'on a de plus cher (repris à moitié prix) jusqu'à repasser dessous.
- **La boutique** (au menu) : des chaussons (400 €, les pas portent à 60 %), une grosse torche (600 €), des gants (900 €, les bras tiennent 0,9 m de plus), des sangles (1 500 €, on porte moitié plus lourd), qu'on garde ; une trousse de secours (300 €, le premier coup du fantôme ne blesse pas) et un réveil à lancer (250 €, touche G : il sonne là où l'on regarde et le fantôme y court), qui ne servent qu'une fois, trois au plus de chaque. Tout se règle dans `scripts/regles.gd`.
- **La fin** : gagné si le quota est dans la zone à 6 h, ou si l'on klaxonne le camion une fois le quota atteint. Perdu si l'aube se lève sur un camion trop vide, ou si plus personne n'est en vie. Klaxonner sans le quota ne fait que prévenir la chose.

Tous les réglages sont dans `scripts/regles.gd`.

## Comment c'est fait

| fichier | ce qu'il fait |
| --- | --- |
| `scripts/regles.gd` | tous les nombres du jeu, et le catalogue des meubles |
| `scripts/principal.gd` | le menu, le réseau, la partie : ce que l'hôte décide et redit aux autres |
| `scripts/maison.gd` | la maison : l'invention de son plan, d'où sortent les murs, les portes, les sols, les lampes, la cour, le camion, et la grille où marche la chose |
| `scripts/amenagement.gd` | meubler chaque pièce selon son métier |
| `scripts/objet.gd` | un objet : son dessin, les mains qui le tiennent, le portage, la casse |
| `scripts/joueur.gd` | un porteur, vivant ou mort, et ses bras |
| `scripts/creature.gd` | le fantôme : son corps et ses poses, entendre, voir, marcher, buter, chasser |
| `scripts/chat.gd` | les votes, les spectateurs de paille, la lecture du chat de Twitch |
| `scripts/micro.gd` | le niveau du micro (rien n'est enregistré ni envoyé) |
| `scripts/sons.gd` | les sons, fabriqués au lancement |
| `scripts/interface.gd` | ce qui s'écrit à l'écran : le menu, les pages, la partie, la pause, la fin |
| `scripts/charte.gd` | l'allure des écrans : les fontes, les couleurs, les boutons, les champs, les cadres |
| `scripts/decor_menu.gd` | le manoir la nuit, derrière le menu |
| `polices/` | les deux fontes libres, avec leur licence |
| `scripts/compte.gd` | le compte : se connecter, rester connecté, le pseudo |
| `scripts/salon.gd` | le salon en ligne : son code, qui y est, relier les joueurs |
| `supabase.sql` | les tables et les fonctions du salon, dans le Supabase de Stone Valley |
| `outils/faux-service.js` | un faux service de comptes et de salons, pour les essais |
| `outils/essai-en-ligne.js` | l'essai en ligne : trois navigateurs, un salon |
| `outils/construire.sh`, `outils/pwa.js` | construire l'application web installable, dans `site/` |
| `outils/essai-pwa.js` | l'essai de l'application : le manifeste, le service worker, jouer sans réseau |
| `outils/essai-session.js` | l'essai de la session commune : connecté au portail, on l'est dans le jeu en arrivant |
| `outils/banc.js` | ce qui se vérifie sans Godot |
| `outils/godot.sh` | lancer Godot 4.3, la version officielle, téléchargée et vérifiée |
| `.github/workflows/site.yml` | à chaque envoi : les essais, puis la publication sur GitHub Pages |
| `scripts/tactile.gd` | jouer du doigt : le joystick, le regard, les boutons |
| `scripts/essai.gd` | les essais sans écran |

**Le compte** : la connexion passe par le service de comptes de Supabase, avec la clé publique du projet (faite pour être dans le jeu). Le jeu ne lit que qui l'on est et le pseudo de sa sauvegarde ; il **n'écrit jamais** dans la sauvegarde de Stone Valley (`vp_comptes`), et n'a rien changé à la base. Le pseudo choisi ici est gardé sur le compte lui-même (ses métadonnées). Le mot de passe n'est pas gardé : seul un jeton de reprise l'est, sur l'appareil (`user://compte.json`), effacé quand on se déconnecte. Pour l'instant le pseudo qu'un invité annonce à l'hôte est cru sur parole : la preuve (le jeton du compte, `compte.jeton`) servira au jeu en ligne.

**Le salon en ligne** (`scripts/salon.gd`, `supabase.sql`) : Supabase ne porte que le salon. Trois tables (`pf_salons`, `pf_membres`, `pf_signaux`) et six fonctions (`pf_salon_creer`, `_rejoindre`, `_etat`, `_signal`, `_partir`, `_quitter`), dans le projet « Vallée de pierre », à côté de celles de Stone Valley et sans y toucher. Les tables sont fermées : on n'y accède que par les fonctions, réservées aux comptes connectés, et chacun n'y voit que son salon. Le salon sert à se trouver : pendant qu'on attend, le jeu lui demande une fois par seconde qui est là et ce qu'on lui a laissé, et les navigateurs s'y échangent de quoi se relier (WebRTC). Puis la partie passe **directement d'un joueur à l'autre**, chaque invité relié à l'hôte : la base ne voit rien de la nuit. Un salon que son hôte quitte est effacé ; un salon oublié l'est au bout d'un quart d'heure.

Deux limites, connues : sur un ordinateur, hors d'un navigateur, Godot demande une extension pour WebRTC (webrtc-native) que le projet ne porte pas, donc **le jeu en ligne se joue dans un navigateur** ; et les joueurs se trouvent à travers leurs box avec un serveur STUN public, sans relais : derrière certains réseaux (des réseaux mobiles, des réseaux d'entreprise), deux joueurs peuvent ne pas réussir à se relier.

**Les e-mails** (confirmer un compte, changer de mot de passe) sont envoyés par le projet Supabase, pas par le jeu. Deux réglages du projet en décident, dans Authentication :
- *URL Configuration › Redirect URLs* doit contenir `https://stonevalleyoff-ai.github.io/Portefaix/**` : c'est ce qui permet au lien d'un e-mail de ramener au jeu. Sinon il ramène au site par défaut du projet, et la page « Nouveau mot de passe » du jeu ne s'ouvre pas.
- l'envoi lui-même : le service d'e-mails fourni par Supabase est limité à quelques envois par heure, et réservé aux adresses de l'équipe du projet. Pour de vrais joueurs, il faut y brancher un service d'envoi (*Emails › SMTP Settings*).

Le jeu lit ce que le lien rapporte dans l'adresse de la page (un jeton, ou une erreur), s'en sert, et l'en efface aussitôt.

**Le réseau** : l'hôte fait foi. Il fait seul tomber les meubles, penser la chose, compter le chargement et dépouiller les votes, et le redit aux autres vingt fois par seconde. Chaque joueur ne mène que son porteur, et demande le reste à l'hôte (prendre, lâcher, pousser, klaxonner). Tout le monde bâtit la même maison d'après une graine donnée au départ.

## Les essais

```
outils/godot.sh --headless --path . --import            # la première fois
outils/godot.sh --headless --path . -- --essai          # une partie seul, jouée par le programme
outils/godot.sh --headless --path . -- --essai-reseau   # un hôte et un invité sur la même machine
outils/godot.sh --headless --path . -- --essai-compte   # la connexion, contre un faux service de comptes local
```

Chacun sort avec le code 0 si tout passe. Sans écran, Godot écrit des lignes `Parameter "m" is null` : c'est son rendu factice qui ne connaît pas les maillages, sans effet sur le jeu.

L'essai en ligne joue dans trois navigateurs (il lui faut Playwright et son Chromium) : trois comptes se connectent, l'un ouvre un salon, les deux autres y entrent par son code, la nuit commence et ils se voient bouger. Les comptes et le salon passent par un faux service ; la partie passe pour de bon d'un navigateur à l'autre.

```
outils/construire.sh
node outils/essai-en-ligne.js site
```

Construire l'application web, dans `site/`, et l'essayer (le manifeste, le service worker, le jeu relancé et joué sans réseau) :

```
outils/construire.sh
node outils/essai-pwa.js site
```

À chaque envoi sur `main`, GitHub refait tout cela (`.github/workflows/site.yml`) : la syntaxe, le banc, les trois essais sans écran, la construction, l'essai de l'application, puis la publication sur GitHub Pages.

`--essai` vérifie d'abord douze maisons inventées, puis joue la maison d'essai, toujours la même (une graine négative).

## Où en est le prototype

- **Vérifié dans Godot 4.3, sans écran** : les deux essais passent (105 vérifications seul, 17 en réseau, 37 pour les comptes ; avec `--en-ligne`, le vrai service refuse bien un compte qui n'existe pas).
- **Vérifié dans Chromium, l'application installable** : l'essai passe (11 vérifications) : le manifeste et ses icônes, le service worker qui s'installe et garde le jeu entier, le jeu relancé et joué seul réseau coupé.
- **Vérifié dans Chromium** (WebGL 2, un téléphone émulé de 844 sur 390, de vrais touchers) : l'export web se charge, le menu passe au doigt, une partie commence, le joystick fait marcher jusque dans le salon, le pouce droit tourne le regard pendant qu'on marche, « Courir » reste enfoncé, « Torche » éteint la lampe. Deux pouces à la fois : le gauche tenant le joystick, le droit glisse et revient sans que la vue saute, puis glisse et la vue tourne.
- **Vérifié dans trois Chromium à la fois** : l'essai en ligne passe (28 vérifications). Et les fonctions du salon, dans un Postgres local : les codes, six porteurs au plus, la nuit commencée fermée aux nouveaux, le ménage des vieux salons, tout refusé sans compte.
- **Dans la base** (le 11 novembre 2026) : le schéma `supabase.sql` est appliqué à « Vallée de pierre ». Les trois tables sont fermées, les six fonctions du salon sont réservées aux comptes connectés (sans compte, le service répond 401), et rien de Stone Valley n'a changé.
- **Vérifié dans Chromium, les comptes** : créer un compte, demander un nouveau mot de passe, revenir par un lien expiré puis par un bon, choisir le nouveau mot de passe (contre le faux service ; aucun vrai e-mail n'est parti).
- **Pas encore vérifié** : un vrai e-mail de confirmation ou de mot de passe, reçu et cliqué (il dépend des réglages du projet Supabase, ci-dessus) ; l'installation sur un vrai téléphone (Android, iPhone) ; la publication sur GitHub Pages ; le salon en ligne entre deux vraies maisons, à travers deux box ; une connexion réussie avec un vrai compte Stone Valley (l'essai joue contre un faux service qui répond comme le vrai) ; le clavier du téléphone dans les champs de la page de connexion ; une partie jouée par une personne ; le jeu sur un vrai téléphone (la vitesse du rendu, la taille des boutons sous de vrais pouces) ; le micro ; le vrai chat de Twitch (seule la lecture de ses lignes est essayée) ; le réseau entre deux machines.
