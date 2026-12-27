// Affichage « Moderne (16/9) » de Dofus Retro (EMU129-155) : le jeu garde sa taille et se cale à gauche de la fenêtre, le
// chat prend la place libre à sa droite et une mini carte le remplace dans la barre du bas. Dans le Retro, l'application
// dessine ce panneau. Ici c'est le jeu, avec les contrôles du chat, pour que le navigateur et le jeu installé l'aient tous deux.
class dofus.graphics.gapi.ui.banner.WidescreenPanel
{
   var api;
   var _banner;
   var _mcBackground;
   var _mcMap;
   var _nInterval;
   var _nWidth;
   var _oPlaces;
   static var DISPLAY_STYLE = "widescreenpanels";
   static var MIN_WIDTH = 150;
   static var CHECK_DELAY = 1000;
   static var MARGIN = 5;
   static var HEADER_HEIGHT = 24;
   static var CONSOLE_HEIGHT = 21;
   static var ALWAYS_ON_FILTER = 1;
   static var BORDER_COLOR = 16777215;
   static var HEADER_COLOR = 5327420;
   static var CHAT_COLOR = 14012330;
   // Des profondeurs laissées libres par les symboles de core.swf : sous le chat dans la barre, sous les émoticônes dans le chat
   static var BACKGROUND_DEPTH = -16378;
   static var MAP_DEPTH = -15932;
   // Bandeau sans nom derrière la ligne de saisie
   static var CONSOLE_BACKGROUND_DEPTH = -14469;
   static var MAP_AREA = {x:0,y:17,width:368,height:108};
   function WidescreenPanel(oBanner)
   {
      this._banner = oBanner;
      this.api = oBanner.api;
      this._nWidth = 0;
      this._nInterval = _global.setInterval(this,"update",CHECK_DELAY);
      this.update();
   }
   function get isShown()
   {
      return this._nWidth > 0;
   }
   function get map()
   {
      return this._mcMap._mcMiniMap;
   }
   // La fenêtre change de taille sans que le jeu en soit prévenu en « showAll » : elle est mesurée régulièrement
   function update()
   {
      if(this._banner._name == undefined)
      {
         this.destroy();
         return undefined;
      }
      var isWanted = this.api.kernel.OptionsManager.getOption("DisplayStyle") == DISPLAY_STYLE;
      var nWidth = !isWanted ? 0 : getFreeWidth();
      this.setWidth(nWidth < MIN_WIDTH ? 0 : nWidth);
   }
   // Au centre, le lecteur noircit les côtés du jeu, qui a en plus son propre cache noir
   function placeGame(bOnLeft)
   {
      Stage.align = !bOnLeft ? "" : "L";
      this.api.ui._parent.MASK._visible = !bOnLeft;
      _root._loaderBorder._visible = !bOnLeft;
   }
   function destroy()
   {
      _global.clearInterval(this._nInterval);
      this.placeGame(false);
      this.api.ui.sideWidth = 0;
   }
   // Place à droite du jeu quand il occupe toute la hauteur de la fenêtre, dans les unités du jeu
   static function getFreeWidth()
   {
      Stage.scaleMode = "noScale";
      var nWindowWidth = Stage.width;
      var nWindowHeight = Stage.height;
      Stage.scaleMode = "showAll";
      if(!(nWindowHeight > 0))
      {
         return 0;
      }
      return Math.floor(nWindowWidth * Stage.height / nWindowHeight - Stage.width);
   }
   function setWidth(nWidth)
   {
      if(nWidth == this._nWidth)
      {
         return undefined;
      }
      if(!this.isShown)
      {
         this.savePlaces();
         this.showMap();
      }
      this._nWidth = nWidth;
      this.api.ui.sideWidth = nWidth;
      this.placeGame(this.isShown);
      if(this.isShown)
      {
         this.drawBackground();
         this.moveChat();
      }
      else
      {
         removeClip(this._mcBackground);
         removeClip(this._mcMap);
         this.restorePlaces();
      }
   }
   // Le canal des informations ne se coupe pas : sa case est rangée hors de l'écran, et y reste
   function getMovedParts()
   {
      var chat = this._banner.chat;
      var parts = [chat._txtChat,this._banner._txtConsole,this._banner._btnHelp];
      var i = 0;
      while(i <= dofus.managers.ChatManager.TYPE_GAME_EVENTS)
      {
         if(chat["_btnFilter" + i] != undefined && i != ALWAYS_ON_FILTER)
         {
            parts.push(chat["_btnFilter" + i]);
         }
         i = i + 1;
      }
      return parts;
   }
   function savePlaces()
   {
      var chat = this._banner.chat;
      chat.open(true);
      chat.isDetached = true;
      this._banner.getInstanceAtDepth(CONSOLE_BACKGROUND_DEPTH)._visible = false;
      var parts = this.getMovedParts();
      this._oPlaces = {};
      var i = 0;
      while(i < parts.length)
      {
         this._oPlaces[parts[i]._name] = {x:parts[i]._x,y:parts[i]._y};
         i = i + 1;
      }
      this._oPlaces.chat = {width:chat._txtChat.width,height:chat._txtChat.height};
      this._oPlaces.console = {width:this._banner._txtConsole._width};
   }
   function restorePlaces()
   {
      var chat = this._banner.chat;
      var parts = this.getMovedParts();
      var i = 0;
      while(i < parts.length)
      {
         parts[i]._x = this._oPlaces[parts[i]._name].x;
         parts[i]._y = this._oPlaces[parts[i]._name].y;
         i = i + 1;
      }
      chat._txtChat.setSize(this._oPlaces.chat.width,this._oPlaces.chat.height);
      this._banner._txtConsole._width = this._oPlaces.console.width;
      this._banner.getInstanceAtDepth(CONSOLE_BACKGROUND_DEPTH)._visible = true;
      chat.isDetached = false;
   }
   function moveChat()
   {
      var chat = this._banner.chat;
      var nLeft = Stage.width;
      var nHeight = Stage.height;
      var nTextTop = MARGIN + HEADER_HEIGHT;
      var nConsoleTop = nHeight - MARGIN - CONSOLE_HEIGHT;
      chat._txtChat._x = nLeft - chat._x + MARGIN + 2;
      chat._txtChat._y = nTextTop - chat._y + 2;
      chat._txtChat.setSize(this._nWidth - 2 * MARGIN - 4,nConsoleTop - nTextTop - 4);
      this.moveFilters(nLeft);
      this._banner._btnHelp._x = nLeft + MARGIN + 1;
      this._banner._btnHelp._y = nConsoleTop + 1;
      this._banner._txtConsole._x = nLeft + MARGIN + 22;
      this._banner._txtConsole._y = nConsoleTop + 3;
      this._banner._txtConsole._width = this._nWidth - 2 * MARGIN - 24;
   }
   // Les canaux gardent leur ordre de la barre, alignés à droite de l'en-tête
   function moveFilters(nLeft)
   {
      var chat = this._banner.chat;
      var filters = [];
      for(var sName in this._oPlaces)
      {
         if(sName.indexOf("_btnFilter") == 0 && chat[sName]._visible)
         {
            filters.push({control:chat[sName],x:this._oPlaces[sName].x});
         }
      }
      filters.sortOn("x",Array.NUMERIC);
      var nStep = Math.min(16,(this._nWidth - 2 * MARGIN - 8) / filters.length);
      var i = 0;
      while(i < filters.length)
      {
         filters[i].control._x = nLeft + this._nWidth - MARGIN - 6 - (filters.length - i) * nStep - chat._x;
         filters[i].control._y = MARGIN + (HEADER_HEIGHT - 12) / 2 - chat._y;
         i = i + 1;
      }
   }
   function drawBackground()
   {
      this._mcBackground = this._banner.createEmptyMovieClip("_mcWidescreenBackground",BACKGROUND_DEPTH);
      var nLeft = Stage.width;
      var nHeight = Stage.height;
      var nInnerWidth = this._nWidth - 2 * MARGIN;
      // Le fond déborde de la scène : une fraction de pixel laisserait voir la carte au bord de la fenêtre
      this.fill(nLeft,-2,this._nWidth + 4,nHeight + 4,BORDER_COLOR);
      this.fill(nLeft + MARGIN,MARGIN,nInnerWidth,HEADER_HEIGHT,HEADER_COLOR);
      this.fill(nLeft + MARGIN,MARGIN + HEADER_HEIGHT,nInnerWidth,nHeight - 3 * MARGIN - HEADER_HEIGHT - CONSOLE_HEIGHT,CHAT_COLOR);
      this.fill(nLeft + MARGIN,nHeight - MARGIN - CONSOLE_HEIGHT,nInnerWidth,CONSOLE_HEIGHT,CHAT_COLOR);
      // Sans ce gestionnaire, un clic sur le panneau irait à la carte
      this._mcBackground.onPress = function()
      {
      };
      this._mcBackground.useHandCursor = false;
   }
   function fill(nX, nY, nWidth, nHeight, nColor)
   {
      drawRectangle(this._mcBackground,nX,nY,nWidth,nHeight,nColor);
   }
   static function drawRectangle(mc, nX, nY, nWidth, nHeight, nColor)
   {
      mc.beginFill(nColor,100);
      mc.moveTo(nX,nY);
      mc.lineTo(nX + nWidth,nY);
      mc.lineTo(nX + nWidth,nY + nHeight);
      mc.lineTo(nX,nY + nHeight);
      mc.lineTo(nX,nY);
      mc.endFill();
   }
   // Un clip placé sous zéro, avec les symboles, ne se laisse pas retirer
   static function removeClip(mc)
   {
      mc.swapDepths(mc._parent.getNextHighestDepth());
      mc.removeMovieClip();
   }
   function showMap()
   {
      var area = MAP_AREA;
      this._mcMap = this._banner.chat.createEmptyMovieClip("_mcWidescreenMap",MAP_DEPTH);
      this._mcMap._x = area.x;
      this._mcMap._y = area.y;
      drawRectangle(this._mcMap,0,0,area.width,area.height,CHAT_COLOR);
      // La carte du symbole est centrée en (50, 50)
      this._mcMap.attachMovie("MiniMap","_mcMiniMap",1,{_x:area.width / 2 - 50,_y:area.height / 2 - 50,gapi:this.api.ui,wideArea:{width:area.width,height:area.height}});
      var mcMask = this._mcMap.createEmptyMovieClip("_mcMask",2);
      drawRectangle(mcMask,0,0,area.width,area.height,0);
      this._mcMap._mcMiniMap.setMask(mcMask);
   }
}
