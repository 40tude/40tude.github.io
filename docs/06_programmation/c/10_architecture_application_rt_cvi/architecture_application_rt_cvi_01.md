---
published: true
author: 40tude
lang: fr
layout: default
title: "Architecture d'application temps réel avec CVI - 01"
description: "Une application temps réel avec LabWindows/CVI, côté cible RT : threads, serveur TCP, tâche temps réel, puis tests sous Windows et sur la cible."
image: docs/06_programmation/c/10_architecture_application_rt_cvi/assets/hoteuir.webp
twitter:
  card: summary_large_image
parent: "ANSI C"
#math: mathjax
date: 2013-10-19 16:40:59
last_modified_date: 2026-12-14 22:52:38
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Épisode 01
{: .no_toc .fs-5 }


{: .note }
> Ce billet est une série en **2 épisodes**. On construit le squelette d'une application temps réel avec LabWindows/CVI : un client Windows, un serveur sur la cible RT et un petit protocole de messages entre les deux.
>
> * [Épisode 00]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi.md%}) : le cahier des charges, l'interface graphique et le code de l'hôte Windows, avec les types CommandMessage et DataMessage qui structurent les échanges.
> * [Épisode 01]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi_01.md%}) **(vous êtes ici)** : le code de la cible temps réel (threads, serveur TCP, tâche RT), puis la mise en œuvre sous Windows et sur une vraie cible.



<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/runontarget.webp"
    alt="Fenêtre Host connectée à la cible 192.168.0.20 et Debug Output de CVI : Target received a connect command"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Épisode 01 : le client Windows dialogue avec le serveur qui tourne sur la cible temps réel.</figcaption>
</figure>


Dans l'[épisode 00]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi.md%}), on a posé le cahier des charges et écrit le client Windows : l'interface graphique, les callbacks qui envoient des CommandMessage et la fonction Client() qui traite les DataMessage reçus. On passe maintenant de l'autre côté du câble réseau, sur la cible temps réel.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Le code de la cible temps réel

Il est temps maintenant de s'intéresser au code qui tourne sur la cible temps réel. On va commencer classiquement par la fonction main().

Heu... Si j'ai bien compris ce que j'ai lu dans les autres articles sur CVI RT, j'avais retenu que dans le cas du code qui tourne sur la cible, on créait une DLL et que la fonction d'entrée s'appelait RTmain(). Pourquoi on parle de main() ici ?

Oui, oui, c'est vrai, cela dit dans notre cahier des charges, il faut qu'en cas de besoin, on puisse faire tourner notre code sur une machine Windows classique. Dans ce cas-là, y aura bien un main() classique... Allez on passe au code tout va s'expliquer :

```cpp
#ifdef _LINK_CVI_LVRT_
void CVIFUNC_C RTmain (void){
#else
void main (int argc, char *argv[]){
#endif

  int     tcpThreadFunctionID=0;
  HANDLE  mainThreadHandle;

  if(InitCVIRTE(0,0,0) == 0)
    return;    /* out of memory */

  DebugPrintf("Target just started...\n");

  gTaskInitialized = FALSE;
  gTaskRunning     = FALSE;

  // Increase the priority of the main thread
  mainThreadHandle = GetCurrentThread();
  #ifdef _LINK_CVI_LVRT_
    SetThreadPriority(mainThreadHandle,THREAD_PRIORITY_TIME_CRITICAL);
  #else
    SetThreadPriority(mainThreadHandle,THREAD_PRIORITY_HIGHEST);
  #endif

  CmtNewThreadPool (1, &gThreadPool);
  CmtScheduleThreadPoolFunction (gThreadPool, TCPThreadFunction, NULL, &tcpThreadFunctionID);

  while( !RTIsShuttingDown() && !gExit){
    if(gTaskInitialized && gTaskRunning){
      RunTask();
    }else
      Sleep(50);
  }

  if (gThreadPool)
    // CmtDiscardThreadPool waits for the thread function to exit.
    CmtDiscardThreadPool (gThreadPool);

  DebugPrintf("Target is about to exit.\n");
  CloseCVIRTE ();
}
```

J'ai fait l'impasse sur le haut du code source, là où il y a les headers, les variables globales etc. Cela dit, on commence fort... En fait on utilise la macro _LINK_CVI_LVRT_ qui n'est définie que si et seulement si la cible de l'application est une DLL à déployer sur une cible temps-réel. De manière plus précise cette macro est définie si le projet a une Target Type de type DLL (voir le menu Build/Target Type) et si dans le menu "Build/Target Settings..." on a pris soin de préciser sur la boîte de dialogue qu'on voulait un Run-time Support de type Real-time Only.

Pour le reste, si dans "Build/Target Settings..." la cible du projet est une application de type console, alors le code :

```cpp
#ifdef _LINK_CVI_LVRT_
void CVIFUNC_C RTmain (void){
#else
void main (int argc, char *argv[]){
#endif
```

Va se traduire par :

```cpp
void main (int argc, char *argv[]){
```

Alors que si la cible du projet est effectivement un code temps réel, les lignes :

```cpp
#ifdef _LINK_CVI_LVRT_
void CVIFUNC_C RTmain (void){
#else
void main (int argc, char *argv[]){
#endif
```

Vont se traduire par :

```cpp
void CVIFUNC_C RTmain (void){
```

Si vous avez des doutes sur ce que je viens de dire, utilisez l'option Options/Preprocess Source File de l'environnement de développement CVI.

Ensuite, je passe sur les détails, mais selon la cible sur laquelle l'application est déployée, via la fonction SetThreadPriority() on change la priorité du [thread]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#threads) principal. Sur cible RT on le met à THREAD_PRIORITY_TIME_CRITICAL alors que si le code va tourner sous Windows dans une application de type console, le thread aura la priorité THREAD_PRIORITY_HIGHEST.

Ensuite, avec les fonctions CmtNewThreadPool() et CmtScheduleThreadPoolFunction(), on crée un pool de threads qui contient un seul thread et on lance ce dernier. C'est a priori un peu idiot d'avoir un pool de threads avec un seul thread. Cela dit on est dans un template et si dans votre application vous devez avoir un thread qui prend en charge le log des données, il suffira de créer un pool de 2 threads et de les lancer. Quoi qu'il en soit, ici le thread complémentaire s'appelle TCPThreadFunction.

Faisons un break... En effet, il est important de bien comprendre ce qui se passe. On a un code sur une cible temps réel qui comporte deux threads. L'un d'entre eux est en priorité maximum alors que le second a une priorité normale. Ce qui va être fait dans la suite, c'est que le thread de priorité normale va gérer la communication avec le host Windows alors que le thread principal, qui est en priorité maximum, aura la charge de la tâche RT. C'est d’ailleurs ce qu'il fait puisque dès que le thread "normal" est lancé, voici le code que l'on peut voir dans le main de la tâche RT.

```cpp
while( !RTIsShuttingDown() && !gExit){
  if(gTaskInitialized && gTaskRunning){
    RunTask();
  }else
    Sleep(50);
}
```

En gros cela veut dire : tant que la cible n'est pas en train de rebooter (voir l'aide de la fonction RTIsShuttingDown()) et qu'on n'a pas reçu l'ordre de s'arrêter (gExit est à TRUE) alors...

Ben alors, si la tâche RT à faire tourner est initialisée (gTaskInitialized est à TRUE) et prête à tourner (c'est vrai, je réalise que le nom de la variable gTaskRunning est mal choisi. J'aurais mieux fait de l'appeler gTaskCanRun ou un truc comme ça) alors...

Eh bien dans ce cas on fait tourner la tâche, sinon, le thread s'endort pour 50 ms ce qui permet à l'autre thread de priorité moindre d'avoir une chance de s'exécuter afin, par exemple, de traiter les messages en provenance de l'hôte Windows.

On le voit, on quitte la boucle Tant Que si et seulement si l'hôte Windows nous le demande ou si la cible temps-réel redémarre. Si tel est le cas, le thread principal [invoque]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#call-vs-invoke) la fonction CmtDiscardThreadPool() afin d'attendre que le thread de moindre priorité s'arrête et relâcher les ressources utilisées pour la gestion du pool. Si dans votre code vous avez plus d'un thread secondaire vous n'avez rien à modifier ici.

Le code du thread principal se termine classiquement après le CloseCVIRTE().

Maintenant on a le choix. Soit on continue à étudier le code du thread principal soit on regarde le code du second thread que l'on vient de mettre en route. Pile, Face... Allez c'est Pile, on continue avec le thread de plus basse priorité. Je rappelle que ce dernier a été lancé via la ligne :

```cpp
CmtScheduleThreadPoolFunction (gThreadPool, TCPThreadFunction, NULL, &tcpThreadFunctionID);
```

Dans cet appel, TCPThreadFunction est un pointeur de fonction sur la routine qui sera exécutée en tant que thread. Bien, bien... Que fait donc cette fonction ? Voici son code :

```cpp
static int CVICALLBACK TCPThreadFunction(void *functionData){

  RegisterTCPServer(TCP_PORT, TCPServerCallback, NULL);
  while( !RTIsShuttingDown() && !gExit )
    ProcessTCPEvents();
  UnregisterTCPServer(TCP_PORT);
  return 0;
}
```

Le thread de priorité normale commence donc par s'enregistrer en tant que serveur TCP/IP et ensuite, il part dans une boucle Tant Que. Attention, il faut bien remarquer la nature de la condition d'arrêt de la boucle. Ici aussi on a mis "!RTIsShuttingDown() && !gExit". En effet, rappelez-vous que dans le thread principal, si ce dernier quitte sa propre boucle, il invoque alors CmtDiscardThreadPool qui de son côté garde la main tant que les threads du pool en question ne s'arrêtent pas. Bref, il est donc important de soigner les conditions d'arrêt du thread secondaire.

Pour le reste, dans sa boucle le thread secondaire ne fait que dispatcher les événements TCP grâce à la fonction ProcessTCPEvents(). Si jamais un événement TCP apparaît, c'est la fonction mentionnée dans l'appel à RegisterTCPServer() qui sera invoquée. On parle donc ici de la fonction TCPServerCallback() dont voici le code :

```cpp
static int CVICALLBACK TCPServerCallback(unsigned handle, int xType, int errCode, void *ignored){

  int             error=0;
  CommandMessage  Cmd;
  DataMessage     Message;

  switch( xType ) {

    case TCP_CONNECT:
      DebugPrintf("Target received a connect command\n");
      // if not yet connected, accept the connection
      if( gTcpHandle == TCP_INVALID_CONNECTION) {
        gTcpHandle = handle;
        Message.KindOf = STATUS_MESSAGE;
        sprintf(Message.Status, "Target received a connect command\n");
        SendParameters(&Message);
        errChk (SetTCPDisconnectMode(gTcpHandle,TCP_DISCONNECT_AUTO));
      } else
        // otherwise reject it - allow only one client at one time
        errChk (DisconnectTCPClient(handle));
    break;

    case TCP_DISCONNECT:
      DebugPrintf("Target received a disconnect command\n");
      if( gTcpHandle==handle )
        gTcpHandle = TCP_INVALID_CONNECTION;
    break;

    case TCP_DATAREADY:
      if( gTcpHandle==handle ) {
        errChk(ServerTCPRead(handle, &Cmd, sizeof(Cmd), 0));
        // Process incoming command
        switch(Cmd.Action) {

          case SHUTDOWN_COMMAND:    // Stop the whole program
            DebugPrintf("Target received a shutdown command\n");
            gTaskRunning = FALSE;
            gExit = TRUE;
          break;

          case START_COMMAND:       // Start the loop
            DebugPrintf("Target received a start command\n");
            Message.KindOf = STATUS_MESSAGE;
            sprintf(Message.Status, "Target received a start command\n");
            SendParameters(&Message);
            ReadParameters(&Cmd);
            InitializeTask();
            gTaskRunning = TRUE;
          break;

          case STOP_COMMAND:            // Stop the loop
            DebugPrintf("Target received a stop command\n");
            Message.KindOf = STATUS_MESSAGE;
            sprintf(Message.Status, "Target received a stop command\n");
            SendParameters(&Message);
            gTaskRunning = FALSE;
          break;

          default:
          break;
        }
      }
    break;
  }
Error:
  return error;
}
```

Arrêtez de râler et ne vous laissez pas impressionner. En fait dans la fonction TCPServerCallback(), il y a un gros switch qui gère 3 cas possibles : TCP_CONNECT, TCP_DISCONNECT et TCP_DATAREADY. Ah ben tiens, cela ressemble bigrement à la fonction Client() qui gérait ce qui se passait sur le réseau pour l'hôte Windows.

Comme on va le voir, le plus intéressant bien sûr c'est le cas TCP_DATAREADY où en fait on va faire exactement la même chose que ce que l'on avait fait dans le host Windows. Un second switch pour gérer les différents types de commandes reçues.

Vous voyez bien que ce n'est pas si compliqué. Bon allez, on y va mais on y va vite car tout ou presque a déjà été expliqué quand on parlait de l'application hôte sous Windows.

Je passe sur le cas TCP_DISCONNECT.

En ce qui concerne le cas TCP_CONNECT on commence par vérifier si on n'a pas déjà une connexion avec un autre client. Voir le "if( gTcpHandle == TCP_INVALID_CONNECTION)". En effet, sous réserve que partout ailleurs dans le code on s'assure que la variable globale gTcpHandle soit correctement maintenue, si elle vaut TCP_INVALID_CONNECTION cela signifie qu'il n'y a pas de connexion en cours et donc qu'on peut accepter la requête.

Si jamais il y a déjà une connexion avec un client, on déconnecte le dernier arrivé avec la fonction DisconnectTCPClient(). Charge au client de gérer le refus de connexion de la part du serveur.

Cependant, si on n'a pas encore de client connecté, alors on lui envoie un message et on utilise SetTCPDisconnectMode pour préciser la façon dont on veut que le handle de communication soit géré au cas où le client se déconnecterait sans nous prévenir.

En fait, le seul truc vraiment intéressant dans le cas TCP_CONNECT, c'est la façon dont la cible envoie un message au client. Re-voilà les 3 lignes de code qui se chargent du boulot :

```cpp
Message.KindOf = STATUS_MESSAGE;
sprintf(Message.Status, "Target received a connect command\n");
SendParameters(&Message);
```

Là franchement, je pense qu'on peut aller vite car on a déjà tout dit. L'application utilise le champ KindOf pour indiquer quel type de message elle va envoyer (ici un message de statut, voir le STATUS_MESSAGE dans le code source). Ensuite elle initialise le champ Status de la variable Message et zou, elle envoie le tout sur le réseau via la fonction SendParameters().

Je ne reviens pas sur les types de données utilisés. On en a largement parlé dans l'étude du code de l'hôte Windows. Cela dit, regardons la fonction SendParameters() (qui est très mal nommée, elle devrait s'appeler SendMessageToHost ou un truc de ce style). Voici son code :

```cpp
int SendParameters(const DataMessage *Msg){

  int   error=0;

  ServerTCPWrite(gTcpHandle, Msg, sizeof(*Msg), 0);
  return error;
}
```

Heu... T'as pas un peu l'impression de te fiche de nous là quelquefois ? Sérieux, y a un simple ServerTCPWrite et tu nous ponds une fonction rien que pour ça ? Ok... J'avoue.

Cela dit, j'attire votre attention qu'en cas de problème il sera peut-être nécessaire de revoir la façon dont vous envoyez des données à l'hôte Windows. En effet, TCP envoie les données par paquet. On ne peut pas savoir a priori comment il va s'organiser même si on est sûr qu'il va tout envoyer. Par exemple si on a 2222 octets à envoyer il va peut-être faire 1, 2 ou 8 paquets. On ne sait pas. Enfin bref, si vos structures DataMessage commencent à être de taille importante (typiquement supérieures à 512 octets ou 8 Ko je sais plus très bien), il sera peut-être utile de vous inspirer du code ci-dessous pour les faire circuler sur le réseau :

```cpp
void SendMessageToHost2(const char *Something, const int length){

  int   numBytesWritten=0;

  // Write in a loop until all data has been written.
  while (numBytesWritten < length)
    numBytesWritten += ServerTCPWrite(gTcpHandle, Something+numBytesWritten, length-numBytesWritten, 0);
  return;
}
```

Oui bien sûr, si vous utilisez ce type de fonction pour envoyer des données sur le réseau, de l'autre côté, côté lecture donc, il faudra faire un truc similaire. Par exemple, la fonction callback Client() qui tourne sur l'hôte Windows pourrait ressembler à ça :

```cpp
static int CVICALLBACK Client(unsigned handle, int xType, int errCode, void *ignored){

  DataMessage Message;
  int         numBytesRead=0;

  switch( xType ) {
    case TCP_DISCONNECT:
      if(ghTCPConv == handle)
        DisconnectCallback(PANEL, 0, EVENT_COMMIT, NULL, 0, 0);
    break;

    case TCP_DATAREADY:
      if(ghTCPConv==handle) {
        while (numBytesRead < sizeof(Message))
          numBytesRead += ClientTCPRead(handle, (char*)(&Message)+numBytesRead, sizeof(Message)-numBytesRead, 0);

        // Incoming message or info from the target
        switch(Message.KindOf) {
        .....
```

On a vu les cas TCP_DISCONNECT et TCP_CONNECT. Il ne nous reste plus qu'à étudier le cas TCP_DATAREADY. Quitte à être un peu lourd je rappelle qu'on gère ce cas lorsque des données sont disponibles et à l'intention du serveur qui tourne sur la cible RT. Donc ce sont les cas où l'hôte Windows envoie des commandes (Start, Stop etc.). Re-voilà le code pour le TCP_DATAREADY côté serveur, sur la cible temps réel :

```cpp
case TCP_DATAREADY:
  if( gTcpHandle==handle ) {
    errChk(ServerTCPRead(handle, &Cmd, sizeof(Cmd), 0));

    // Process incoming command
    switch(Cmd.Action) {

      case SHUTDOWN_COMMAND:    // Stop the whole program
        DebugPrintf("Target received a shutdown command\n");
        gTaskRunning = FALSE;
        gExit = TRUE;
      break;

      case START_COMMAND:       // Start the loop
        DebugPrintf("Target received a start command\n");
        Message.KindOf = STATUS_MESSAGE;
        sprintf(Message.Status, "Target received a start command\n");
        SendParameters(&Message);
        ReadParameters(&Cmd);
        InitializeTask();
        gTaskRunning = TRUE;
      break;

      case STOP_COMMAND:            // Stop the loop
        DebugPrintf("Target received a stop command\n");
        Message.KindOf = STATUS_MESSAGE;
        sprintf(Message.Status, "Target received a stop command\n");
        SendParameters(&Message);
        gTaskRunning = FALSE;
      break;

      default:
      break;
    }
  }
break;
```

Là je vais faire très vite puisqu'on a déjà tout vu ou presque lorsque l'on s'intéressait au code de l'hôte sous Windows. Je vous renvoie donc vers le code en question. Cela dit, notez la façon dont sont mises à jour les variables globales gTaskRunning et gExit et rappelez-vous qu'elles ont une influence directe sur l'exécution du thread principal et du thread secondaire.

Pour le reste notez l'utilisation du DebugPrintf qui permet, lorsque le code de la cible s'exécute dans une application de type console sous Windows, en mode Debug dans l'environnement CVI, d'avoir un log dans la fenêtre Debug Output de ce dernier.

Je rappelle aussi que sous réserve d'avoir un écran connecté sur la cible temps réel, il est tout à fait licite d'utiliser la fonction printf(). En mode Release ce n'est sans doute pas une bonne idée mais bon, en mode Debug elle peut rendre de très bons services.

Dans le cas START_COMMAND il est peut-être bon de s'intéresser aux lignes suivantes :

```cpp
ReadParameters(&Cmd);
InitializeTask();
gTaskRunning = TRUE;
```

On n'est pas gêné par la gestion des erreurs. C'est une très mauvaise idée ! Que se passe-t-il si la fonction InitializeTask() ne se passe pas bien ? gTaskRunning passe quand même à TRUE et le thread principal va lancer RunTask() alors que tout n'est pas prêt. Pas sérieux tout ça ! Pour rappel voilà le code du thread principal qui est en priorité haute et qui représente vraiment la tâche temps réel :

```cpp
while( !RTIsShuttingDown() && !gExit){
  if(gTaskInitialized && gTaskRunning){
    RunTask();
  }else
    Sleep(50);
}
```

Quoi qu'il en soit, voici le code de la fonction ReadParameters() qui se trouve dans le fichier bench.c. En faisant ainsi, on se force à séparer le code général de l'application RT du code qui est spécifique à la tâche temps réel à exécuter. En effet, tout le code du source target.c est très générique et peut potentiellement être utilisé quelle que soit la tâche à faire tourner. Cela dit, la lecture et le dispatching des paramètres reçus de la part de l'hôte Windows est vraiment spécifique à votre application. C'est donc une bonne idée que de les séparer.

```cpp
int ReadParameters(const CommandMessage *Cmd){

  int   error=0;

  memcpy(gChan_In, Cmd->Chan_In, sizeof(Cmd->Chan_In));
  gRate = Cmd->Rate;
  return error;
}
```

Il n'y a vraiment pas grand-chose. Cela dit cette fonction permettra dans un code de plus grande envergure d'isoler l'endroit où, ayant reçu un CommandMessage, on dispatchera les paramètres. Ici c'est simple, en paramètre, on reçoit une chaîne de caractères et une valeur double. Un simple memcpy et une [affectation]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#assignment-vs-initialization) résolvent notre "problème". Dans vos applications il faudra peut-être faire plus. Encore une fois on étudie un template, une coquille vide et certaines fonctions peuvent paraître inutiles pour l'instant. Tiens, par exemple, on peut se demander à quoi sert le

```cpp
int error=0;
```

N'oubliez pas que dans vos applications vous souhaiterez peut-être utiliser des macros de type errChk ou DAQmxErrChk. Auquel cas il suffira simplement de modifier votre code comme suit :

```cpp
int ReadParameters(const CommandMessage *Cmd){

  int   error=0;

  errChk(memcpy(gChan_In, Cmd->Chan_In, sizeof(Cmd->Chan_In)));
  gRate = Cmd->Rate;

Error :
  return error;
}
```

Je parlais de coquille vide. Étudions maintenant le code de la fonction InitializeTask() qui lui aussi se trouve dans le source nommé bench.c car l'initialisation est spécifique à votre tâche temps réel :

```cpp
int InitializeTask(void){

  int           error=0;
  DataMessage Message;

  DebugPrintf("Task Initializing...\n");
  Message.KindOf = STATUS_MESSAGE;
  sprintf(Message.Status, "Task initialized\n");
  SendMessageToHost(&Message);

  gTaskInitialized=TRUE;
  DebugPrintf("Task Initialized\n");
  return error;
}
```

L'objectif de cette fonction est de permettre principalement d'initialiser ce qu'il y a à initialiser. Je pense surtout aux tâches temps réel qui utilisent DAQmx. Dans ce cas, c'est ici qu'il faudra configurer les tâches DAQmx etc.

Dans le cadre du template, la seule chose importante à noter c'est que la variable globale gTaskInitialized passe à TRUE à la fin de la fonction (sous réserve bien sûr que tout se soit bien passé).

Si je récapitule, après avoir reçu un START_COMMAND, et sous réserve que tout se passe bien, on lit et on distribue les paramètres reçus, on initialise la tâche RT si besoin (au passage la variable gTaskInitialized est passée à TRUE) et pour finir, la variable gTaskRunning passe elle aussi à TRUE. Regardez encore une fois le code ci-dessous :

```cpp
ReadParameters(&Cmd);
InitializeTask();
gTaskRunning = TRUE;
```

Autrement dit, c'est tout bon, on peut lancer notre tâche RT en toute sécurité. Rappelez-vous le code du thread principal :

```cpp
while( !RTIsShuttingDown() && !gExit){
  if(gTaskInitialized && gTaskRunning){
    RunTask();
  }else
    Sleep(50);
}
```

Il ne nous reste donc plus qu'à étudier le code de la fonction RunTask() que voici, que voilà :

```cpp
int RunTask(void){

  int         error=0;
  DataMessage Message;
  int         CurrentIteration=0;

    while ((CurrentIteration < 50) && gTaskRunning){
        CurrentIteration++;
        DebugPrintf("Iteration %d\n", CurrentIteration);
        Sleep(50);
    }
    gTaskRunning = FALSE;

    Message.KindOf = UPDATE_DATA_MESSAGE;
    Message.OneValue=gOneValue+Timer();
    SendMessageToHost(&Message);

    Message.KindOf = STATUS_MESSAGE;
    sprintf(Message.Status, "Bench done\n");
    SendMessageToHost(&Message);

    Message.KindOf = DONE_MESSAGE;
    SendMessageToHost(&Message);
    return error;
}
```

Encore une fois on est dans un template de code donc il n'y a pas grand-chose de bien sexy. Le truc le plus **important** c'est de s'assurer que :

* Soit le thread s'arrête tout seul au bout d'un certain temps ou un certain nombre d'itérations (c'est l'option qu'on a choisie ici). Faut être sûr dans ce cas que cela va arriver. Hein, vous confirmez, pas d'embrouilles avec ces histoires ? Ok.
* Soit que le thread s'endort suffisamment longtemps pour que les autres threads de l'application, et entre autres le thread qui reçoit les commandes de la part de l'application Windows, aient une chance de s'exécuter. Par exemple, dans ce cas il faudrait que le second thread ait l'opportunité de recevoir un message stop afin de mettre à FALSE la variable globale gTaskRunning ce qui reviendra à arrêter notre thread de haute priorité.

Ici on a fait simple. On fait en sorte que le thread sorte de la boucle au bout de 50 itérations. Notez la présence dans la condition de la boucle de la variable gTaskRunning. De même, notez que tout de suite après la boucle "tant que" on met gTaskRunning à FALSE.

Le reste ? Rien de nouveau. On en profite pour émettre des messages à l'intention de l'hôte Windows. C'est normalement "crystal clear" pour vous à ce stade. On renvoie une valeur, un message et on informe l'hôte que le code RT est terminé.

Bon ben voilà, on a terminé. Y a plus qu'à voir si tout fonctionne.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Mise en œuvre sur une machine Windows

Dans le Workspace il y a deux projets. Un pour l'hôte Windows et un autre pour la cible temps réel. Faites-en sorte que le projet Target soit le projet actif.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/target.webp"
    alt="Workspace CVI template.cws avec les projets Host et Target, target.c ouvert"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le workspace contient deux projets. On commence par rendre le projet Target actif.</figcaption>
</figure>


Vérifiez ensuite ses paramètres. Mettez-le en mode Debug (Build/Configuration/Debug), assurez-vous que l'on va construire un exécutable (Build/Target Type/Executable) et enfin que l'application sera de type console.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/console.webp"
    alt="Target Settings du projet Target en Debug : exécutable target_dbg.exe, Create console application coché"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pour tester sous Windows, la cible est construite comme une application console, en mode Debug.</figcaption>
</figure>


Maintenant, cliquez sur **CTRL + M** pour construire le projet Target.

Ensuite rendez le projet Host actif.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/host.webp"
    alt="Workspace CVI avec le projet Host rendu actif, en surbrillance"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>On rend ensuite le projet Host actif pour construire le client Windows.</figcaption>
</figure>


Là normalement il n'y a rien à vérifier. Appuyez sur **CTRL + M** pour construire l'application Windows. Quand c'est fait, cliquez droit sur le nom du projet et choisissez Execute. L'interface graphique devrait apparaître à l'écran. Ne touchez à rien, il faut qu'on lance la cible.

Avec ALT+TAB revenez sous CVI. Allez dans le menu Windows et assurez-vous que la fenêtre Debug Output est visible. Ensuite, cliquez droit sur le projet Target et choisissez l'option Set Active Project. Faites **SHIFT + F5** pour lancer le code de la cible. Une fenêtre de type console apparaît alors à l'écran. Jouez avec ALT+TAB pour avoir CVI en fond et les fenêtres console et Host bien en évidence. Cliquez enfin sur Connect. Vous devriez voir des messages dans la fenêtre Debug Output de CVI. Cliquez sur Start... Amusez-vous et testez le comportement des deux codes.

**Attention**, tout à la fin, cliquez sur le bouton Shutdown (pour arrêter le code de la cible). La console doit disparaître de l'écran. Ensuite, et uniquement ensuite, cliquez sur la croix pour fermer l'application cliente. Cela dit, si jamais vous cliquez dans le mauvais ordre ou si vous cliquez sur Disconnect avant d'arrêter le client, normalement ce n'est pas un problème. Vous êtes juste bon pour relancer le client (clic droit sur le projet Host et sélection de l'option Execute), vous reconnecter, arrêter la cible, arrêter le client.

Enfin bref, amusez-vous... Lisez le contenu de la liste déroulante qui contient le log sur la fenêtre cliente. Pensez à arrêter la tâche RT avec le bouton Stop alors qu'elle est en cours d'exécution (les messages défilent dans la fenêtre Debug Output). Faites aussi un test en fermant la fenêtre cliente avec la croix en haut à droite alors que la console est toujours à l'écran. Allez-y, prenez le temps de bien comprendre le comportement des deux applications.

Voilà un exemple de ce que vous devriez avoir à l'écran.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/runwindows.webp"
    alt="Exécution sous Windows : fenêtre Host connectée à 127.0.0.1, console de la cible et fenêtre Debug Output qui affiche les itérations puis la commande stop"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le client et la cible tournent sur la même machine Windows (127.0.0.1).</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Mise en œuvre avec une cible RT

Je considère ici que la cible est correctement connectée au PC via un câble réseau et que tout fonctionne correctement de ce point de vue (pas de problème de pare-feu etc.).

Côté Workspace, il va falloir s'assurer que tout est paré afin de déployer le code RT sur la cible. Rendez le projet Target actif. Dans le menu Build/Target Type choisissez l'option Dynamic Link Library. Ensuite, toujours dans le menu Build configurez les Target Settings comme suit :

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/targetRT.webp"
    alt="Target Settings du projet Target pour la cible temps réel : target_dbg.dll, support Real-time only"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Pour la vraie cible, le projet Target devient une DLL avec un support Real-time only.</figcaption>
</figure>


Vous aurez noté que le paramètre Real-time function tracing est sur Disable. Normal, on n'a rien mis dans le code pour en tirer parti pour l'instant.

Bon allez, clic droit sur le projet Host et sélectionnez l'option Execute pour voir apparaître la fenêtre du client Windows à l'écran. Ceci fait, si la flèche verte de CVI est grisée (Debug Project) pensez à aller dans le menu Run/Switch Execution Target et à choisir votre cible RT. Allez, ceci fait, lancez un bon vieux **SHIFT + F5** pour que CVI compile, link et déploie la version Debug du code RT sur la cible.

La suite vous la connaissez. Par exemple, voilà ce que je vois dans la fenêtre de l'application hôte ainsi que dans la fenêtre Debug Output de CVI quand je me connecte avec l'application cliente.

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/runontarget.webp"
    alt="Fenêtre Host connectée à la cible 192.168.0.20 et Debug Output de CVI : Target received a connect command"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Le client Windows connecté à la vraie cible temps réel (192.168.0.20).</figcaption>
</figure>


On remarque que l'adresse IP sur la fenêtre a été changée (ici c'est 192.168.0.20). Ensuite, il y a comme d'habitude un message "Target just started..." dans la fenêtre Debug Output de CVI. Après avoir lu ce message qui m'indique que le serveur est opérationnel sur la cible, j'ai cliqué sur le bouton Connect du client Windows. C'est alors ensuite que j'ai obtenu le message "Target received a connect command" dans la list box de l'interface.

Le reste, franchement vous connaissez par cœur. Allez, à vous de jouer...




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Conclusion

Ce fut long, détaillé et je l'espère instructif. Oubliez les tests, les trucs et les machins pratiques. Les seules choses qui comptent vraiment sont :

* L'architecture de l'application : pour pouvoir l'utiliser efficacement à votre avantage, vous devez vraiment la comprendre. Allez, prenez une page blanche, faites un croquis et écrivez ce que vous avez retenu.
* La façon dont on a construit les messages. Vous devez vous approprier les types DataMessage et CommandMessage.
* Le double switch case dans les fonctions callback TCP/IP.
* La façon dont est organisé le Workspace, les deux Projects et les codes sources

Bon allez, vous êtes fatigués... Pas de problème, fermez tout, éteignez tout. Oubliez cet article et CVI. Demain sera un autre jour et dites-vous bien que la seule chose qu'il faut vraiment comprendre c'est l'architecture présentée.




----

| Épisode précédent | Épisode suivant |
|:---|---:|
| [← Épisode 00 : le code de l'hôte Windows]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi.md%}) | [Retour à l'épisode 00 : le code de l'hôte Windows ↺]({%link docs/06_programmation/c/10_architecture_application_rt_cvi/architecture_application_rt_cvi.md%}) |
