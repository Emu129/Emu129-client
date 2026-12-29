// Tchat du 16/9 dessiné par la page web, en HTML (EMU129-306). Seule la page d'Emu129-client-ruffle sait le faire : elle le
// dit avec la variable webChat. Ailleurs (jeu installé, lecteur Flash), WidescreenPanel dessine le panneau dans le jeu.
// La page intercepte deux adresses, sans réseau : SEND reçoit nos événements, RECEIVE répond au prochain geste du joueur.
// La logique reste ici : la page renvoie une touche ou un lien, et la barre du bas la traite comme si le tchat était à elle.
class dofus.graphics.gapi.ui.banner.WebChat
{
   var api;
   var _aEvents;
   var _banner;
   var _panel;
   var _bHasStateChanged = false;
   var _bOnRight = false;
   var _bIsSending = false;
   var _bIsShown = false;
   var _bIsStopped = false;
   // Vrai le temps de traiter une touche : le texte de la page est alors dans la saisie du jeu
   var _bIsTyping = false;
   var _sLayout;
   // Le tchat que la page montre : un seul à la fois, le dernier créé
   static var _oCurrent;
   static var SEND = "chat-panel/send";
   static var RECEIVE = "chat-panel/receive";
   static var ALWAYS_ON_FILTER = 1;
   static var BORDER_SIZE = 5;
   // oBanner : absente avant l'entrée en jeu (WaitingChat), le panneau est alors vide et sans saisie
   function WebChat(oPanel, oBanner, oAPI)
   {
      this._panel = oPanel;
      this._banner = oBanner;
      this.api = oAPI;
      this._aEvents = [];
      _oCurrent.stop();
      _oCurrent = this;
      this.push({action:"start",waiting:toFlag(oBanner == undefined),filters:this.getFilters(),prefix:oBanner.chatPrefix,maxLength:dofus.Constants.MAX_MESSAGE_LENGTH + dofus.Constants.MAX_MESSAGE_LENGTH_MARGIN});
      this.receive();
   }
   static function isAvailable()
   {
      return _root.webChat == "true";
   }
   function get isShown()
   {
      return this._bIsShown;
   }
   function get isTyping()
   {
      return this._bIsTyping;
   }
   function destroy()
   {
      this.setLayout(false,false,false,false);
      this.stop();
   }
   // Un autre prend la suite : la page garde le panneau affiché
   function stop()
   {
      this._bIsStopped = true;
   }
   // Avant l'entrée en jeu, les cases que la barre du bas aura : le canal des admins pour les seuls maîtres du jeu
   function hasFilter(nType)
   {
      if(this._banner != undefined)
      {
         return this._banner.chat["_btnFilter" + nType] != undefined;
      }
      if(nType == dofus.managers.ChatManager.TYPE_ADMIN)
      {
         return this.api.datacenter.Player.isAuthorized == true;
      }
      return nType != dofus.managers.ChatManager.TYPE_COMMANDS && (nType != dofus.managers.ChatManager.TYPE_VIP || this.api.datacenter.Player.vipRemainingTime != undefined);
   }
   // Le canal des informations d'erreur ne se coupe pas : il n'a pas de case
   function getFilters()
   {
      var aEnabled = this.api.lang.getConfigText("CHAT_FILTERS");
      var aFilters = [];
      var i = 0;
      while(i <= dofus.managers.ChatManager.LAST_TYPE)
      {
         if(this.hasFilter(i) && i != ALWAYS_ON_FILTER && (aEnabled[i - 1] == undefined || aEnabled[i - 1] == 1))
         {
            aFilters.push(i + ":" + this.api.lang.getText("CHAT_TYPE" + i).split("|").join(" "));
         }
         i = i + 1;
      }
      return aFilters.join("|");
   }
   function setLayout(isWanted, bOnRight, bLimited, bDark)
   {
      var oEvent = {action:"layout",wanted:toFlag(isWanted),onRight:toFlag(bOnRight),limited:toFlag(bLimited),dark:toFlag(bDark)};
      var sLayout = oEvent.wanted + oEvent.onRight + oEvent.limited + oEvent.dark;
      if(sLayout != this._sLayout)
      {
         this._sLayout = sLayout;
         this.push(oEvent);
         this._bOnRight = bOnRight;
         this.alignGame(isWanted && this._bIsShown);
      }
   }
   // Le jeu touche le tchat : la place que ni l'un ni l'autre ne prend reste de l'autre côté du jeu (EMU129-344)
   function alignGame(bNextToChat)
   {
      if(!this._bIsStopped)
      {
         Stage.align = !bNextToChat ? "" : !this._bOnRight ? "L" : "R";
         this.drawBorders(bNextToChat);
      }
   }
   // Ruffle ne dessine plus ses bandes noires autour du jeu : MASK cache ce qui déborde, sauf un liseré blanc au bord
   function drawBorders(bAreDrawn)
   {
      var mcRoot = this.api.ui._parent;
      mcRoot._mcWebChatBorders.removeMovieClip();
      _root._loaderBorder._visible = !bAreDrawn;
      if(!bAreDrawn)
      {
         return undefined;
      }
      var mcBorders = mcRoot.createEmptyMovieClip("_mcWebChatBorders",mcRoot.getNextHighestDepth());
      var nWidth = Stage.width + 2 * BORDER_SIZE;
      dofus.graphics.gapi.ui.banner.WidescreenPanel.drawRectangle(mcBorders,- BORDER_SIZE,- BORDER_SIZE,nWidth,BORDER_SIZE,0);
      dofus.graphics.gapi.ui.banner.WidescreenPanel.drawRectangle(mcBorders,- BORDER_SIZE,Stage.height,nWidth,BORDER_SIZE,0);
      dofus.graphics.gapi.ui.banner.WidescreenPanel.drawRectangle(mcBorders,- BORDER_SIZE,0,BORDER_SIZE,Stage.height,0);
      dofus.graphics.gapi.ui.banner.WidescreenPanel.drawRectangle(mcBorders,Stage.width,0,BORDER_SIZE,Stage.height,0);
   }
   function addMessage(oMessage)
   {
      this.push({action:"message",type:oMessage.type,color:oMessage.color,darkColor:dofus.graphics.gapi.ui.banner.WidescreenPanel.getTextColor(oMessage.color),time:oMessage.timestamp,text:oMessage.text});
   }
   function clear()
   {
      this.push({action:"clear"});
   }
   function setPrefix(sPrefix)
   {
      this.push({action:"prefix",prefix:sPrefix});
   }
   function setText(sText)
   {
      this.push({action:"input",text:sText});
   }
   function insert(sText)
   {
      this.push({action:"insert",text:sText});
   }
   function focus()
   {
      this.push({action:"focus"});
   }
   // Une touche tapée dans le jeu va au tchat, qui prend la main : le jeu ne la verra pas remonter
   function type(sText)
   {
      this.api.kernel.KeyManager.forgetPressedKeys();
      this.push({action:"type",text:sText});
   }
   // Canaux affichés, heure et défilement : envoyés une seule fois, même si plusieurs changent ensemble
   function updateState()
   {
      this._bHasStateChanged = true;
      this.send();
   }
   function getState()
   {
      var aVisible = [];
      var i = 0;
      while(i <= dofus.managers.ChatManager.LAST_TYPE)
      {
         aVisible.push(toFlag(this.api.kernel.ChatManager.isTypeVisible(i)));
         i = i + 1;
      }
      return {action:"state",visible:aVisible.join(","),times:toFlag(this.api.kernel.OptionsManager.getOption("TimestampInChat")),scrolling:toFlag(this._banner.chat.isAutoScrollingEnabled)};
   }
   function push(oEvent)
   {
      if(!this._bIsStopped)
      {
         this._aEvents.push(oEvent);
         this.send();
      }
   }
   // Un envoi à la fois : les événements arrivent dans l'ordre, et ceux d'un même instant partent ensemble
   function send()
   {
      if(this._bIsSending || this._aEvents.length == 0 && !this._bHasStateChanged)
      {
         return undefined;
      }
      this._bIsSending = true;
      _global.setTimeout(this,"flush",1);
   }
   function flush()
   {
      var aEvents = this._aEvents;
      this._aEvents = [];
      if(this._bHasStateChanged)
      {
         this._bHasStateChanged = false;
         aEvents.push(this.getState());
      }
      var oRequest = new LoadVars();
      oRequest.count = aEvents.length;
      var i = 0;
      while(i < aEvents.length)
      {
         for(var sName in aEvents[i])
         {
            if(aEvents[i][sName] != undefined)
            {
               oRequest[sName + i] = aEvents[i][sName];
            }
         }
         i = i + 1;
      }
      var ref = this;
      var oAnswer = new LoadVars();
      oAnswer.onLoad = function()
      {
         ref._bIsSending = false;
         ref.send();
      };
      oRequest.sendAndLoad(SEND,oAnswer,"POST");
   }
   function receive()
   {
      var ref = this;
      var oGesture = new LoadVars();
      oGesture.onLoad = function(bSuccess)
      {
         if(!bSuccess || this.action == "stop" || ref._bIsStopped)
         {
            return undefined;
         }
         ref.receive();
         ref.onGesture(this);
      };
      oGesture.load(RECEIVE);
   }
   function onGesture(oGesture)
   {
      switch(oGesture.action)
      {
         case "shown":
            this.show(oGesture.shown == "1");
            break;
         case "changeSide":
            this._panel.changeSide();
            break;
         case "clear":
            this.api.kernel.ChatManager.clear();
      }
      if(this._banner == undefined)
      {
         return undefined;
      }
      switch(oGesture.action)
      {
         case "key":
            this.onKey(oGesture);
            break;
         case "link":
            this._banner.href({params:oGesture.parameters});
            break;
         case "filter":
            this._banner.chat.selectFilter(Number(oGesture.type),oGesture.selected == "1");
            this._banner.filterChanged({filter:Number(oGesture.type),selected:oGesture.selected == "1"});
            break;
         case "prefixMenu":
            this.openPrefixMenu();
            break;
         case "closeMenu":
            ank.gapi.controls.PopupMenu.currentPopupMenu.remove();
      }
   }
   // Le menu s'ouvre au bouton de la barre, caché : la page a mis la souris à côté du sien
   function openPrefixMenu()
   {
      this._banner.click({target:this._banner._btnHelp});
      ank.gapi.controls.PopupMenu.currentPopupMenu.layoutContent(_root._xmouse,_root._ymouse,true);
   }
   function show(bShow)
   {
      if(this._bIsShown == bShow)
      {
         return undefined;
      }
      this._bIsShown = bShow;
      this.alignGame(bShow);
      this._panel.setWebLayout(bShow);
      if(bShow)
      {
         this.clear();
      }
      if(bShow && this._banner != undefined)
      {
         this.setPrefix(this._banner.chatPrefix);
         var aMessages = this.api.kernel.ChatManager.messages;
         var i = 0;
         while(i < aMessages.length)
         {
            this.addMessage(aMessages[i]);
            i = i + 1;
         }
      }
      this.api.kernel.ChatManager.refresh(true);
   }
   // text : la saisie au moment de la touche ; left : ce que la page y a laissé
   function onKey(oGesture)
   {
      var txtConsole = this._banner._txtConsole;
      txtConsole.text = oGesture.text;
      this._bIsTyping = true;
      this.api.kernel.KeyManager.processChatKey(Number(oGesture.code),Number(oGesture.character),oGesture.control == "1",oGesture.shift == "1");
      this._bIsTyping = false;
      // Sinon la barre prendrait la prochaine lettre tapée dans le jeu pour la suite de ce raccourci
      this._banner._lastKeyIsShortcut = false;
      if(txtConsole.text != oGesture.left)
      {
         this.push({action:"input",text:txtConsole.text,sent:oGesture.left});
      }
      txtConsole.text = "";
   }
   static function toFlag(bValue)
   {
      return !bValue ? 0 : 1;
   }
}
