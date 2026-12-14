---
published: true
author: 40tude
lang: fr
layout: default
title: "Architecture d'application temps réel avec CVI - 00"
description: "Une application temps réel avec LabWindows/CVI, côté hôte Windows : interface graphique, callbacks et messages échangés avec la cible via TCP."
image: docs/06_programmation/c/10_architecture_application_rt_cvi/assets/hoteuir.webp
twitter:
  card: summary_large_image
parent: "ANSI C"
#math: mathjax
date: 2013-10-19 16:39:59
last_modified_date: 2026-12-14 22:52:38
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 00
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **2 épisodes**. On construit le squelette d'une application temps réel avec LabWindows/CVI : un client Windows, un serveur sur la cible RT et un petit protocole de messages entre les deux.
>
> * [Épisode 00]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi.md%}) **(vous êtes ici)** : le cahier des charges, l'interface graphique et le code de l'hôte Windows, avec les types CommandMessage et DataMessage qui structurent les échanges.
> * [Épisode 01]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi_01.md%}) : le code de la cible temps réel (threads, serveur TCP, tâche RT), puis la mise en œuvre sous Windows et sur une vraie cible.







<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Introduction

Dans cet article, on va s'intéresser plus à l'architecture sur laquelle pourraient s'appuyer nos futures applications temps réel. Attention, afin de pouvoir se concentrer sur l'architecture et non sur les questions de base, je suppose que vous êtes capables d'installer une cible temps réel et que vous avez déjà écrit une application temps réel simple avec [CVI](https://www.ni.com/cvi){:target="_blank"}. On peut donc maintenant passer à la suite des opérations.

Quel est le cahier des charges ?

* Premièrement, je veux une application qui s'articule en deux gros morceaux. Un bout tournera sous Windows (le client) et l'autre morceau tournera lui sur la cible RT (le serveur).
* Ensuite, je veux qu'afin de tester rapidement le comportement de ce couple d'applications, on puisse facilement faire tourner le code de la cible, au choix, sur une "vraie" cible temps réel ou bien sous forme d'une application de type console sous Windows. Cela se révélera très pratique pour tester rapidement un maximum de choses.
* En trois, il faut qu'un système de messagerie relativement générique soit mis en place afin que l'hôte et la cible puissent communiquer dans un sens (l'hôte Windows envoie des commandes ou des paramètres à la cible temps réel) ou dans l'autre (la cible RT renvoie des résultats ou des messages de statut à l'hôte Windows).

Bon ben voilà, y plus qu'à... On va commencer par le code de l'hôte, ensuite on verra le code qui tourne sur la cible temps réel. Attention, gardez bien en tête que l'on étudie plus une architecture qu'une application prête à l'emploi. L'idée c'est de définir un canevas, un template à partir duquel vous pourrez concevoir votre propre application CVI temps réel. Bref, ne soyez pas surpris si ce dont on va parler ne correspond pas pile poil à ce que vous vouliez faire.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Interface graphique de l'hôte Windows

C'est typiquement ce que l'on voit ci-dessous :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/hoteuir.webp"
    alt="Interface Host de l'hôte Windows : adresse de la cible RT, voie Dev1/ai0 à 10000, boutons Start et Stop, messages de la cible"
    style="max-width: 100%; height: auto;"
/>
<figcaption>L'interface de l'hôte Windows : connexion à la cible, paramètres, contrôle de la tâche RT et retours de la cible.</figcaption>
</figure>


Dans la partie haute on retrouve les contrôles permettant de se connecter-déconnecter à la cible temps réel et/ou lui demander de s'arrêter. Notez que dans le champ qui contient l'adresse IP de la cible on a actuellement "127.0.0.1". Tout laisse donc à penser que l'hôte Windows est en contact avec une cible qui tourne sur la même machine. On est donc ici dans le cas où le code qui sera plus tard déployé sur la cible temps réel tourne, pour l'instant, sous Windows dans une application de type Console.

Dernier point de détail : il n'y a pas de bouton "Quit". Pour arrêter l'hôte, il faut fermer la fenêtre de manière classique via la croix en haut à droite de la fenêtre (je n'aime pas les boutons Quit).

Tiens, pendant qu'on y est... Notez qu'il aurait été quand même plus malin, du point de vue de l'interface graphique, de ne montrer que les contrôles sur lesquels le end-user peut cliquer... Si mes souvenirs sont bons, on appelle ça des interfaces "bio", qui évoluent, qui s'adaptent en fonction du contexte.

La section Parameters de l'interface graphique est là à titre d'exemple. Dans notre cas, l'hôte Windows passera deux paramètres à la cible RT. Une chaîne de caractères (Input Physical Channel, "Dev1/ai0") et un double (Input Rate, 10000.00). Bien sûr ces types de données et leur nombre changeront en fonction de vos applications. Ceci dit, ici, ils vont nous permettre de démontrer comment l'hôte peut passer tout type de données à la cible.

La section RT Task Control de l'interface graphique permet de mettre en œuvre dans notre template les mécanismes de contrôle de la tâche qui s'exécute sur la cible temps réel. Ici on peut au choix lancer la tâche ou l'arrêter. Dans vos applications d'autres options seront peut-être nécessaires, mais bon vous pourrez toujours vous appuyer sur ce qui existe ici afin d'ajuster les options à ce dont vous avez besoin dans votre code.

La dernière section de l'interface graphique concerne les informations et les données qui sont retournées par la cible temps réel. On voit d'une part un paramètre de type double et d'autre part une liste box qui contient des messages d'information (une espèce de log). Encore une fois, le plus important c'est qu'à partir de ce que l'on va faire dans le template, vous puissiez compléter le code afin qu'il corresponde exactement à votre cas.

Deux remarques d'ordre général :

* Premièrement un point de détail cosmétique. On voit qu'il y a pas mal de boutons grisés. En fait c'est une sécurité vis-à-vis de "l'enthousiasme" de l'utilisateur final. Par exemple, tant que l'hôte n'est pas effectivement connecté à la cible, il n'y a pas moyen de cliquer sur le bouton "Disconnect". Idéalement, afin d’alléger l'interface, il faudrait faire en sorte que tant qu'on n'a pas de connexion, hé bien le bouton "Disconnect" ne soit pas visible. On peut aussi, une fois que l'hôte est connecté, changer le label de ce dernier, y écrire "Disconnect" et gérer la déconnexion de la cible la prochaine fois que le end user cliquera sur le bouton. À vous de voir... Cela dit, si dans vos prochaines applications il y a plus de contrôles, il faudra gérer tout cela de manière fine et élégante. Pensez à ces histoires d'interface graphique Bio. Dans le template de code on a utilisé une méthode un peu "bourrin" qui n'est pas très flexible. Si vous avez vraiment beaucoup de contrôles et d'options disponibles il sera peut-être nécessaire de faire une machine d'état pour gérer l'interface. Là aussi, à vous de voir...
* Le deuxième point est beaucoup plus ***important*** alors je vous demande d'être attentif... En effet, la communication entre la cible et l'hôte va se faire via TCP. Cela dit, dans la vraie vie, la cible est potentiellement en train de tourner 24 heures sur 24, 7 jours sur 7. L'hôte Windows est donc un client qui se connecte à un serveur qui tourne sur la cible temps réel. Par voie de conséquence... Tada... Le serveur TCP/IP ***doit*** tourner sur la cible temps réel.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le code de l'hôte Windows

Actuellement le code fait environ 180 lignes. Ce n'est pas énorme et comme on le verra, le source est relativement simple. Voici la [fonction]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) main() qui n'appelle pas de commentaires particuliers.

```cpp
int main(int argc, char *argv[]){

  if(InitCVIRTE(0,argv,0)==0)
    return EXIT_FAILURE;

  if( (ghPanel=LoadPanel(0,"host.uir",PANEL))<0)
    return EXIT_FAILURE;

  DisplayPanel(ghPanel);
  RunUserInterface();
  DiscardPanel(ghPanel);
  return EXIT_SUCCESS;
}
```

Les fonctions callback ConnectCallback() et DisconnectCallback() qui sont attachées aux boutons qui portent respectivement les mêmes noms sont très semblables. Voici le code de la fonction ConnectCallback() :

```cpp
int CVICALLBACK ConnectCallback(int panel, int control, int event, void *callbackData, int eventData1, int eventData2){

  char RTTarget[256]={'\0'};

  if( event == EVENT_COMMIT) {
    GetCtrlVal(panel, PANEL_RTTARGET, RTTarget);
    if( ConnectToTCPServer(&ghTCPConv, TCP_PORT, RTTarget, Client, NULL, 0) < 0)
      MessagePopup("Error", "There was an error connecting to the remote target.");
    else {
      SetCtrlAttribute (panel, PANEL_CONNECT, ATTR_DIMMED, 1);
      SetCtrlAttribute (panel, PANEL_DISCONNECT, ATTR_DIMMED, 0);
      SetCtrlAttribute (panel, PANEL_SHUTDOWN, ATTR_DIMMED,0);
      SetCtrlAttribute (panel, PANEL_START, ATTR_DIMMED,0);
      SetCtrlAttribute (panel, PANEL_STOP, ATTR_DIMMED,1);
    }
  }
  return 0;
}
```

En gros, si on clique sur le bouton Connect, on récupère l'adresse IP sur l'interface graphique (GetCtrlVal) et on tente de se connecter (ConnectToTCPServer) au serveur qui tourne sur la cible RT. Si ce n'est pas possible on prévient (MessagePopup) et on sort. Si la connexion est établie, on gère "comme une brute" les boutons qu'il faut griser ou non avec la fonction SetCtrlAttribute(). Je dis "comme une brute" car vous voyez bien que si demain vous avez plus de contrôles et de boutons sur l'interface graphique la situation va vite devenir ingérable. Au lieu de 5 appels à SetCtrlAttribute vous en aurez 10, 20... Enfin bref, il y a là une grosse source d'ennuis potentiels. Bon ici dans le template on va s'en contenter mais vous êtes prévenus. Faudra faire mieux dans vos propres applications.

Encore une fois, la fonction DisconnectCallback() est très similaire à la fonction ConnectCallback(). Ce n'est pas la peine de perdre du temps là-dessus.

En revanche, les fonctions ShutDown(), Start() et Stop() sont, elles, beaucoup plus intéressantes car on envoie, à partir de l'hôte Windows, des ordres à la cible temps réel ainsi que des informations qui dépendent justement de la commande envoyée. Voici le code de la fonction callback ShutDown() qui est associée au bouton qui porte le même nom :

```cpp
int CVICALLBACK ShutdownCallback(int panel, int control, int event, void *callbackData, int eventData1, int eventData2){

  CommandMessage Cmd;

  if( event == EVENT_COMMIT) {
    Cmd.Action = SHUTDOWN_COMMAND;
    ClientTCPWrite (ghTCPConv, &Cmd, sizeof(Cmd), 0);
    DisconnectFromTCPServer (ghTCPConv);
    ghTCPConv = TCP_INVALID_CONNECTION;

    SetCtrlAttribute (panel, PANEL_CONNECT, ATTR_DIMMED, 1);
    SetCtrlAttribute (panel, PANEL_DISCONNECT, ATTR_DIMMED, 1);
    SetCtrlAttribute (panel, PANEL_SHUTDOWN, ATTR_DIMMED, 1);
    SetCtrlAttribute (panel, PANEL_START, ATTR_DIMMED, 1);
    SetCtrlAttribute (panel, PANEL_STOP, ATTR_DIMMED, 1);
  }
  return 0;
}
```

L'objectif de cette fonction est de permettre à l'hôte Windows de signifier à la tâche temps réel qu'elle doit s'arrêter. La cible temps-réel physique (châssis PXI par exemple) continuera à tourner mais la tâche temps-réel elle ne tournera plus. Il sera donc impossible de se connecter dessus et/ou de lui envoyer des ordres. Dans le cas où la tâche temps-réel tourne sous Windows dans une console, lorsqu'elle reçoit la commande SHUTDOWN, on termine simplement l'application.

Bref, la fonction envoie une commande (un ordre) avec la fonction ClientTCPWrite() puis se déconnecte de la cible avec la fonction DisconnectFromTCPServer(). Ensuite, elle grise les boutons de l'interface graphique en fonction de l'état de l'application.

C'est bien gentil tout ça mais comment on fait pour envoyer une commande ? En fait, on va être amené à définir notre propre protocole de communication. Ici, il faut remarquer qu'une commande, c'est une variable de type CommandMessage (voir la déclaration de la variable Cmd dans la fonction ShutdownCallback()). Le type CommandMessage est quant à lui défini dans le fichier header common.h. Compte tenu de l'organisation du template, le fichier common.h est à inclure dans le projet de l'hôte ainsi que dans celui de la cible temps réel (d'où son nom, common, commun).

Voilà la définition du type CommandMessage qu'on trouve dans le fichier common.h :

```cpp
// Command sent from client to the TCP server running on the target
typedef struct tag_CommandMessage{
  Command Action;
  char    Chan_In[256];
  double  Rate;
} CommandMessage;
```

A priori rien de bien sorcier. Un message de commande, c'est donc une structure qui contient une Action qui est une variable de type Command ainsi que deux autres champs qui sont ici, une chaîne de caractères et un double. Ne perdons pas de temps sur ces deux derniers champs pour l'instant. On verra ça bientôt.

Pour l'instant, faudrait savoir ce que recouvre vraiment le type Command qu'on retrouve dans la structure CommandMessage. Ce type est lui aussi défini dans le fichier common.h. Le voici dans toute sa splendeur :

```cpp
typedef enum tag_Command{
  SHUTDOWN_COMMAND = 0,
  START_COMMAND    = 1,
  STOP_COMMAND     = 2
}Command;
```

Une variable de type Command n'est donc rien d'autre qu'une variable qui ne peut prendre que 3 valeurs possibles (Shutdown, Start ou Stop). Ce typage fort via un typedef et un enum évite les embrouilles au niveau du codage. De plus, si demain vous souhaitez définir vos propres commandes (de l'hôte Windows vers la cible RT), il suffira de venir ajouter un ou plusieurs codes complémentaires au type Command. Par exemple vous pourriez vouloir insérer des ordres du type Pause (PAUSE_COMMAND) et Resume (RESUME_COMMAND).

Ouais, ouais... C'est bien gentil tout ça mais je suis un peu perdu et cela me paraît un peu compliqué. On ne peut pas faire un récapitulatif rapide ?

Pas de problème... Telles que les variables sont définies et typées, l'hôte Windows ne peut envoyer que 3 types de commandes à la cible temps réel (shutdown, start, stop). Ces commandes sont énumérées dans le type Command.

Maintenant qu'on a 3 types de commandes possibles, il est vraisemblable qu'on aura différents types d'informations à faire passer à la cible. Certaines commandes seront peut-être associées à des paramètres alors que d'autres seront à utiliser seules. A cette fin, on définit donc un type CommandMessage qui contient non seulement une des commandes possibles mais aussi les paramètres. Ces derniers sont bien sûr à mettre à jour sur l'hôte avant de les envoyer à la cible temps réel.

La commande Shutdown est une commande simple, impérative car elle ne possède pas de paramètre. C'est pour cette raison que dans le code on met juste à jour le champ Action de la variable Cmd (SHUTDOWN_COMMAND) et zou, on envoie le CommandMessage sur le réseau via ClientTCPWrite. Ensuite, c'est de la littérature, on se déconnecte, on gère l'interface graphique etc. Voici encore une fois, le cœur de la fonction Shutdown() :

```cpp
if( event == EVENT_COMMIT) {
  Cmd.Action = SHUTDOWN_COMMAND;
  ClientTCPWrite (ghTCPConv, &Cmd, sizeof(Cmd), 0);
  DisconnectFromTCPServer (ghTCPConv);
  ghTCPConv = TCP_INVALID_CONNECTION;
  ...
```

Regardons maintenant le code de la fonction Start() qui doit passer des paramètres à la tâche temps réel :

```cpp
int CVICALLBACK StartCallback(int panel, int control, int event, void *callbackData, int eventData1, int eventData2){

  CommandMessage Cmd;

  if(event == EVENT_COMMIT){
    Cmd.Action = START_COMMAND;
    GetCtrlVal (panel, PANEL_AICHANNEL, Cmd.Chan_In);
    GetCtrlVal (panel, PANEL_RATE, &Cmd.Rate);
    ClientTCPWrite (ghTCPConv, &Cmd, sizeof(Cmd), 0);

    SetCtrlAttribute (panel, PANEL_START, ATTR_DIMMED, 1);
    SetCtrlAttribute (panel, PANEL_STOP, ATTR_DIMMED, 0);
  }
  return 0;
}
```

La fonction met le champ Action de la variable Cmd à START_COMMAND. Ensuite, avec les fonctions GetCtrlVal() on alimente les champs Chan_In et Rate de la variable Cmd. Ensuite, c'est classique, on utilise ClientTCPWrite pour envoyer la variable Cmd à la cible. On ne sait toujours pas trop comment elle fait mais la cible temps réel, selon qu'elle reçoit une commande de type START_COMMAND ou SHUTDOWN_COMMAND, se dépatouille avec le contenu du message et passe les bonnes informations à la tâche temps réel. Bon, allez, un dernier pour la route, voilà le code de la fonction Stop() :

```cpp
int CVICALLBACK StopCallback(int panel, int control, int event, void *callbackData, int eventData1, int eventData2){

  CommandMessage Cmd;

  if(event == EVENT_COMMIT) {
    Cmd.Action = STOP_COMMAND;
    ClientTCPWrite (ghTCPConv, &Cmd, sizeof(Cmd), 0);

    SetCtrlAttribute (panel, PANEL_START, ATTR_DIMMED, 0);
    SetCtrlAttribute (panel, PANEL_STOP, ATTR_DIMMED, 1);
  }
  return 0;
}
```

Bon, maintenant c'est de la routine... Il n'y a pas de piège. Au pire, si vous avez encore des problèmes pour comprendre ce qui se passe, relisez ce que l'on a dit à propos de la fonction Shutdown().

La dernière fonction qui reste à expliquer au niveau du client Windows est une fonction qui prend en charge les informations reçues depuis la cible temps réel.

Quoi ? Kessekidit ? Je croyais que la cible temps réel était le serveur et que l'application Windows était un client. Oui, oui, tout cela est vrai. Cela dit, on peut quand même accepter l'idée que la cible temps réel ait des choses à dire au client ("c'est bon, je tourne", "ayé, j'ai fini", "youhou... j'ai des données pour toi").

Si vous revenez dans la fonction ConnectCallback(), vous verrez que l'un des paramètres de la fonction ConnectToTCPServer() est un pointeur de fonction (le nom d'une fonction) qui aura la charge de traiter les messages que l'application Windows recevra en tant que client TCP (Client dans le code source). Pour info, voici le cœur de la fonction ConnectCallback(). Relisez bien la ligne ConnectToTCPServer et au pire passez un peu de temps dans l'aide de CVI.

```cpp
int CVICALLBACK ConnectCallback(int panel, int control, int event, void *callbackData, int eventData1, int eventData2){

  char RTTarget[256]={'\0'};

  if( event == EVENT_COMMIT) {
    GetCtrlVal(panel, PANEL_RTTARGET, RTTarget);
    if( ConnectToTCPServer(&ghTCPConv, TCP_PORT, RTTarget, Client, NULL, 0) < 0)
      MessagePopup("Error", "There was an error connecting to the remote target.");
    else {
    ...
```

Maintenant, voici la définition de la fonction Client() :

```cpp
static int CVICALLBACK Client(unsigned handle, int xType, int errCode, void *ignored){

  DataMessage Message;

  switch( xType ) {
    case TCP_DISCONNECT:
      if(ghTCPConv == handle)
        DisconnectCallback(PANEL, 0, EVENT_COMMIT, NULL, 0, 0);
    break;

    case TCP_DATAREADY:
      if(ghTCPConv==handle) {
        ClientTCPRead(handle, &Message, sizeof(Message), 0);

        // Incoming message or info from the target
        switch(Message.KindOf) {

          case UPDATE_DATA_MESSAGE:
            DebugPrintf("Host received an update data message...\n");
            SetCtrlVal(ghPanel, PANEL_ACTUAL_RATE, Message.OneValue);
          break;

          case STATUS_MESSAGE:
            DebugPrintf("Host received an update data message...\n");
            SetCtrlVal(ghPanel, PANEL_STATUS, Message.Status);
          break;

          case DONE_MESSAGE:
            SetCtrlAttribute (ghPanel, PANEL_START, ATTR_DIMMED, 0);
            SetCtrlAttribute (ghPanel, PANEL_STOP, ATTR_DIMMED, 1);
          break;

          default:
          break;
        }
    }
    break;
  }
  return 0;
}
```

Attention les explications qui suivent sont **très importantes** car on aura une fonction similaire au niveau du serveur sur la cible RT et que c'est ici qu'on montre comment on gère différents types de messages avec différents paramètres. Enfin bref, ouvrez vos yeux et vos oreilles.

En gros, la fonction Client() est une fonction callback presque classique. Son prototype est un peu différent mais son comportement est similaire. Elle a deux types d'événements à gérer : TCP_DISCONNECT et TCP_DATAREADY. On gère ces derniers via un switch classique.

Dans le cas d'un événement de type TCP_DISCONNECT, l'application cliente appelle directement la fonction DisconnectCallback(). Cela peut paraître un peu bizarre. En fait, le truc c'est qu'en faisant de la sorte, on essaiera sans doute de se déconnecter du serveur (ce qui est idiot dans ce cas puisqu'on vient d'être prévenu qu'on avait perdu la communication avec le serveur) mais surtout, on grisera correctement les boutons de l'interface graphique. Enfin bref, pas très intéressant tout ça. La suite l'est beaucoup plus.

Dans le cas d'un événement de type TCP_DATAREADY on commence par vérifier si c'est bien le serveur auquel on s'est connecté qui nous appelle (voir le if(ghTCPConv==handle)). Je rappelle que ghTCPConv est une variable globale dans laquelle le client Windows stocke le N° de conversation que lui a retourné la fonction ConnectToTCPServer(). Si vous êtes perdu relisez le code de la fonction ConnectCallback().

Si c'est bien notre serveur qui nous "téléphone", alors on lit le message envoyé. Dans le code source, de manière très originale, le message est en fait une variable nommée Message et qui est de type DataMessage. Ce type de donnée est défini, lui aussi, dans le fichier common.h.

Voyons à quoi ressemble un DataMessage :

```cpp
typedef struct tag_DataMessage{
  Data    KindOf;
  double  OneValue;
  char    Status[256];
} DataMessage;
```

Autrement dit un DataMessage en provenance de la cible c'est une structure qui contient un champ KindOf ainsi qu'un double et un tableau de caractères. Dans l'esprit, c'est très similaire à ce que l'on avait vu avec les CommandMessage précédemment. En fait, ici aussi le seul truc important c'est le champ KindOf (qui est de type Data). En effet dans vos futures applications vous aurez tout le loisir d'ajouter, à la suite du champ KindOf d'autres paramètres spécifiques à vos besoins (un tableau de doubles qui contient une FFT, une valeur numérique etc.)

Ok... Bon alors, le champ KindOf est de type Data. Très bien mais bon, Data c'est quoi exactement ? En fait vous devriez déjà avoir une petite idée.

Voici le type Data tel qu'il est défini dans le fichier common.h :

```cpp
typedef enum tag_Data{
  UPDATE_DATA_MESSAGE = 0,
  STATUS_MESSAGE      = 1,
  DONE_MESSAGE        = 2
}Data;
```

On a déjà vu ça pour le type Command. Je ne reviens pas sur ce que j'ai déjà dit. En revanche, là où cela devient intéressant, c'est de voir dans le code de la fonction Client() comment tout ça s'organise dans la joie et la bonne humeur. Je reprends donc ici le cœur de la fonction Client() :

```cpp
case TCP_DATAREADY:
  if(ghTCPConv==handle) {
    ClientTCPRead(handle, &Message, sizeof(Message), 0);

    // Incoming message or info from the target
    switch(Message.KindOf) {

      case UPDATE_DATA_MESSAGE:
        DebugPrintf("Host received an update data message...\n");
        SetCtrlVal(ghPanel, PANEL_ACTUAL_RATE, Message.OneValue);
      break;

      case STATUS_MESSAGE:
        DebugPrintf("Host received an update data message...\n");
        SetCtrlVal(ghPanel, PANEL_STATUS, Message.Status);
      break;

      case DONE_MESSAGE:
        SetCtrlAttribute (ghPanel, PANEL_START, ATTR_DIMMED, 0);
        SetCtrlAttribute (ghPanel, PANEL_STOP, ATTR_DIMMED, 1);
      break;

      default:
      break;
    }
}
break;
```

Je suppose ici que dans le code, on sort de la fonction ClientTCPRead() et que les différents champs de la variable Message sont donc alimentés. La première chose que l'on fait ensuite, c'est inspecter le champ KindOf et par la suite, via un second switch on gère les différents types de messages que l'on a pu recevoir de la part de la cible temps réel.

Par exemple, si on a reçu un message de type STATUS_MESSAGE, on sait que ce qui nous intéresse se trouve dans le champ Message.Status. On met alors à jour la liste déroulante de l'interface graphique qui contient le log de l'activité (voir l'appel à SetCtrlVal).

Cependant, si on reçoit un message de type DONE_MESSAGE, on sait a priori que la tâche temps réel est terminée et donc, il n'y a rien à afficher mais on grise en conséquence les boutons Start et Stop de l'interface graphique.

Allez, je vous laisse faire le dernier tout seul... Si on reçoit un message de type UPDATE_DATA_MESSAGE on sait a priori que l'application temps réel nous transmet une valeur qu'il faudrait mettre à jour sur l'interface graphique. On inspecte donc le champ ... de la structure ... et on met à jour l'indicateur graphique qui se nomme ...

Bon on s'amuse, on s'amuse mais vraiment, ce que l'on vient de voir est important.

Vous avez dorénavant une méthode qui permet à l'hôte et à la cible de communiquer en s'envoyant différents types de messages avec plus ou moins de variables à transmettre ou à mettre à jour. Il n'y a pas de restriction ni quant au nombre de messages possibles ni quant aux informations échangées. Le seul truc, c'est d'être très clair lors de la définition des messages, des commandes et d'utiliser un prototypage le plus strict possible. Sinon... Ben sinon, vous risquez d'interpréter un message de type Update comme un message de type Status. Vous irez lire les mauvais champs et ce sera la panique dans votre application.

Respirez un bon coup. Allez prendre un café. Oubliez ce que vous venez de lire et revenez ensuite. Il faut maintenant qu'on étudie le code du serveur sur la cible temps réel.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## À suivre

L'hôte Windows sait maintenant envoyer des commandes et traiter les messages qu'il reçoit. Reste l'autre moitié : le serveur qui tourne sur la cible temps réel, avec ses deux threads de priorités différentes et la tâche RT elle-même. Rendez-vous dans l'[épisode 01]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi_01.md%}), et n'oubliez pas le café.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
|  | [Épisode 01 : le code de la cible RT →]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi_01.md%}) |
