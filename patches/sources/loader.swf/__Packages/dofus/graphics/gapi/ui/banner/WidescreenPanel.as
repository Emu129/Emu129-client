// Affichage « Moderne (16/9) » de Dofus Retro (EMU129-155) : le jeu laisse de la place d'un côté de la fenêtre, le chat s'y
// installe et une mini carte le remplace dans la barre du bas. Dans le Retro, l'application dessine ce panneau. Dans le
// navigateur, la page fait de même (WebChat, EMU129-306) ; dans le jeu installé, c'est le jeu, avec les contrôles du chat.
// Mêmes règles que le Retro (EMU129-256, EMU129-258) : le jeu rétrécit s'il ne reste pas MIN_WIDTH pixels à côté de lui, le
// panneau change de côté avec la flèche de son en-tête, et sa largeur peut être limitée sur un grand écran.
class dofus.graphics.gapi.ui.banner.WidescreenPanel
{
   var api;
   var _banner;
   var _mcBackground;
   var _mcBorders;
   var _mcMap;
   var _nInterval;
   var _oLayout;
   var _oPlaces;
   var _oWebChat;
   static var DISPLAY_STYLE = "widescreenpanels";
   // En pixels de la fenêtre, comme dans le Retro
   static var MIN_WIDTH = 330;
   static var MIN_GAME_WIDTH = 742;
   static var LARGE_WIDTH = 700;
   static var CHECK_DELAY = 1000;
   static var MARGIN = 5;
   static var HEADER_HEIGHT = 24;
   static var CONSOLE_HEIGHT = 21;
   static var ARROW_SIZE = 14;
   static var ALWAYS_ON_FILTER = 1;
   // Couleurs du Retro
   static var BORDER_COLOR = 9208680;
   static var LINE_COLOR = 14012330;
   static var DARK_CHAT_COLOR = 1315341;
   static var LIGHT_CHAT_COLOR = 14012330;
   static var CONSOLE_COLOR = 16777215;
   static var ARROW_COLOR = 3831992;
   static var MAP_COLOR = 14012330;
   // Couleurs des canaux, choisies pour le fond clair de la barre, et celles qui les remplacent sur le fond noir
   static var TEXT_COLORS = "009900:46DF46,009901:46DF46,C10000:FF4646,EB420C:FF7A4D,111111:FFFFFF,222222:E6E6E6,232323:CFCFCF,0066FF:5AA2FF,006699:3DB8EB,663399:B98AE6,DD7700:FF9A2E,737373:ABABAB,663300:CF955A,0000CC:8C8CFF,A3005A:F0559F,1E3ADB:6C86FF";
   // Hauteur du texte en pixels de la fenêtre, et dans le style du chat
   static var TEXT_SIZE = 14;
   static var STYLE_TEXT_SIZE = 10;
   static var CONSOLE_TEXT_HEIGHT = 15;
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
      if(dofus.graphics.gapi.ui.banner.WebChat.isAvailable())
      {
         this._oWebChat = new dofus.graphics.gapi.ui.banner.WebChat(this,oBanner,oBanner.api);
         dofus.graphics.gapi.ui.banner.WaitingChat.close();
      }
      this._nInterval = _global.setInterval(this,"update",CHECK_DELAY);
      this.update();
   }
   function get isShown()
   {
      return this._oLayout != undefined;
   }
   function get isDark()
   {
      return this.isShown && this._oLayout.isDark;
   }
   static function getTextColor(sColor)
   {
      var nIndex = TEXT_COLORS.indexOf(sColor.toUpperCase() + ":");
      return nIndex < 0 ? sColor : TEXT_COLORS.substr(nIndex + 7,6);
   }
   function get webChat()
   {
      return this._oWebChat;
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
      if(this._oWebChat != undefined)
      {
         updateWebChat(this._oWebChat);
         return undefined;
      }
      var oOptions = this.api.kernel.OptionsManager;
      var isWanted = oOptions.getOption("DisplayStyle") == DISPLAY_STYLE;
      var oLayout = !isWanted ? undefined : computeLayout(getWindowSize(),oOptions.getOption("WidescreenPanelOnRight"),oOptions.getOption("LimitWidescreenPanelWidth"));
      if(oLayout != undefined)
      {
         oLayout.isDark = oOptions.getOption("DarkChat");
      }
      this.setLayout(oLayout);
   }
   static function updateWebChat(oWebChat)
   {
      var oOptions = oWebChat.api.kernel.OptionsManager;
      oWebChat.setLayout(oOptions.getOption("DisplayStyle") == DISPLAY_STYLE,oOptions.getOption("WidescreenPanelOnRight"),oOptions.getOption("LimitWidescreenPanelWidth"),oOptions.getOption("DarkChat"));
   }
   function destroy()
   {
      _global.clearInterval(this._nInterval);
      if(this._oWebChat != undefined)
      {
         this._oWebChat.destroy();
         return undefined;
      }
      this.placeGame(undefined);
   }
   static function getWindowSize()
   {
      Stage.scaleMode = "noScale";
      var oSize = {width:Stage.width,height:Stage.height};
      Stage.scaleMode = "showAll";
      return oSize;
   }
   // Place du jeu dans la scène (x, y, scale), et du panneau en unités du jeu. Rien si la fenêtre est trop petite pour les deux.
   static function computeLayout(oWindow, bOnRight, bLimited)
   {
      var nGameWidth = Math.min(oWindow.width,oWindow.height * Stage.width / Stage.height);
      var nPanelWidth = oWindow.width - nGameWidth;
      if(nPanelWidth > LARGE_WIDTH && bLimited)
      {
         nPanelWidth /= 2;
      }
      // Taille d'une unité de la scène, qui remplit la fenêtre, puis du jeu une fois rétréci
      var nStageUnit = nGameWidth / Stage.width;
      if(nPanelWidth < MIN_WIDTH)
      {
         nPanelWidth = MIN_WIDTH;
         nGameWidth = oWindow.width - MIN_WIDTH;
      }
      if(!(nGameWidth >= MIN_GAME_WIDTH))
      {
         return undefined;
      }
      var nUnit = nGameWidth / Stage.width;
      // Le panneau touche le bord de la fenêtre : la place qu'il ne prend pas reste de l'autre côté du jeu
      var nGameLeft = !bOnRight ? nPanelWidth : oWindow.width - nPanelWidth - nGameWidth;
      var nScale = nUnit / nStageUnit;
      var nHeight = Math.ceil(oWindow.height / nUnit);
      var nWidth = Math.ceil(nPanelWidth / nUnit);
      return {x:nGameLeft / nStageUnit,y:Stage.height * (1 - nScale) / 2,scale:nScale,left:!bOnRight ? - nWidth : Stage.width,top:(Stage.height - nHeight) / 2,width:nWidth,height:nHeight,windowWidth:oWindow.width / nUnit,textScale:Math.min(1,TEXT_SIZE / (STYLE_TEXT_SIZE * nUnit)),isOnRight:bOnRight};
   }
   static function isSameLayout(oFirst, oSecond)
   {
      if(oFirst == undefined || oSecond == undefined)
      {
         return oFirst == oSecond;
      }
      for(var k in oFirst)
      {
         if(oFirst[k] != oSecond[k])
         {
            return false;
         }
      }
      return true;
   }
   // Au centre, le lecteur noircit les côtés du jeu, qui a en plus son propre cache noir. Ailleurs, c'est le panneau qui le fait.
   function placeGame(oLayout)
   {
      var isPlaced = oLayout != undefined;
      if(isPlaced)
      {
         ank.utils.RootCoordinates.install();
      }
      else
      {
         this._mcBorders.removeMovieClip();
      }
      Stage.align = !isPlaced ? "" : "L";
      _root._x = !isPlaced ? 0 : oLayout.x;
      _root._y = !isPlaced ? 0 : oLayout.y;
      _root._xscale = _root._yscale = !isPlaced ? 100 : 100 * oLayout.scale;
      this.api.ui._parent.MASK._visible = !isPlaced;
      _root._loaderBorder._visible = !isPlaced;
      this.api.ui.sideArea = !isPlaced ? undefined : {left:oLayout.left,right:oLayout.left + oLayout.width};
   }
   function setLayout(oLayout)
   {
      if(isSameLayout(oLayout,this._oLayout))
      {
         return undefined;
      }
      if(!this.isShown)
      {
         this.savePlaces();
         this.showMap();
      }
      this._oLayout = oLayout;
      this.placeGame(oLayout);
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
      this.api.kernel.ChatManager.refresh(true);
   }
   // La page a fait la place du panneau à côté du jeu : il ne reste ici qu'à cacher le chat et à montrer la mini carte
   function setWebLayout(bShown)
   {
      if(bShown)
      {
         this.savePlaces();
         this.showMap();
      }
      else
      {
         removeClip(this._mcMap);
         this.restorePlaces();
      }
      var parts = this.getMovedParts();
      var i = 0;
      while(i < parts.length)
      {
         parts[i]._visible = !bShown && this._oPlaces[parts[i]._name].isVisible;
         i = i + 1;
      }
   }
   function changeSide()
   {
      toggleSide(this.api);
   }
   static function toggleSide(oAPI)
   {
      oAPI.kernel.OptionsManager.setOption("WidescreenPanelOnRight",!oAPI.kernel.OptionsManager.getOption("WidescreenPanelOnRight"));
   }
   // Le canal des informations ne se coupe pas : sa case est rangée hors de l'écran, et y reste
   function getMovedParts()
   {
      var chat = this._banner.chat;
      var parts = [chat._txtChat,this._banner._txtConsole,this._banner._btnHelp];
      var i = 0;
      while(i <= dofus.managers.ChatManager.LAST_TYPE)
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
         this._oPlaces[parts[i]._name] = {x:parts[i]._x,y:parts[i]._y,isVisible:parts[i]._visible};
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
      scaleText(this._banner._txtConsole,1);
      chat._txtChat.setSize(this._oPlaces.chat.width,this._oPlaces.chat.height);
      this._banner._txtConsole._width = this._oPlaces.console.width;
      this._banner.getInstanceAtDepth(CONSOLE_BACKGROUND_DEPTH)._visible = true;
      chat.isDetached = false;
   }
   function moveChat()
   {
      var chat = this._banner.chat;
      var nLeft = this._oLayout.left;
      var nWidth = this._oLayout.width;
      var nTextTop = this._oLayout.top + MARGIN + HEADER_HEIGHT;
      var nConsoleTop = this._oLayout.top + this._oLayout.height - MARGIN - CONSOLE_HEIGHT;
      chat._txtChat._x = nLeft - chat._x + MARGIN + 2;
      chat._txtChat._y = nTextTop - chat._y + 2;
      var nScale = this._oLayout.textScale;
      // setSize remet le contrôle à l'échelle 1
      chat._txtChat.setSize((nWidth - 2 * MARGIN - 4) / nScale,(nConsoleTop - nTextTop - 4) / nScale);
      scaleText(chat._txtChat,nScale);
      scaleText(this._banner._txtConsole,nScale);
      this.moveFilters();
      this._banner._btnHelp._x = nLeft + MARGIN + 1;
      this._banner._btnHelp._y = nConsoleTop + 1;
      this._banner._txtConsole._x = nLeft + MARGIN + 22;
      this._banner._txtConsole._y = nConsoleTop + (CONSOLE_HEIGHT - CONSOLE_TEXT_HEIGHT * nScale) / 2;
      this._banner._txtConsole._width = nWidth - 2 * MARGIN - 24;
   }
   // Le jeu grossit avec la fenêtre, pas le texte du tchat
   static function scaleText(mc, nScale)
   {
      mc._xscale = mc._yscale = 100 * nScale;
   }
   // Les canaux gardent leur ordre de la barre, alignés à droite de l'en-tête, avant la flèche
   function moveFilters()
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
      var nRight = this.getArrowLeft() - 6;
      var nStep = Math.min(16,(nRight - this._oLayout.left - MARGIN - 4) / filters.length);
      var i = 0;
      while(i < filters.length)
      {
         filters[i].control._x = nRight - (filters.length - i) * nStep - chat._x;
         filters[i].control._y = this._oLayout.top + MARGIN + (HEADER_HEIGHT - 12) / 2 - chat._y;
         i = i + 1;
      }
   }
   function getArrowLeft()
   {
      return this._oLayout.left + this._oLayout.width - MARGIN - 5 - ARROW_SIZE;
   }
   function drawBackground()
   {
      this._mcBackground = this._banner.createEmptyMovieClip("_mcWidescreenBackground",BACKGROUND_DEPTH);
      var mcArea = this._mcBackground.createEmptyMovieClip("_mcArea",1);
      var layout = this._oLayout;
      var nLeft = layout.left;
      var nTop = layout.top;
      var nWidth = layout.width;
      var nHeight = layout.height;
      var nInnerWidth = nWidth - 2 * MARGIN;
      // Le fond déborde de la fenêtre : une fraction de pixel laisserait voir la carte au bord
      drawRectangle(mcArea,!layout.isOnRight ? nLeft - 4 : nLeft,nTop - 2,nWidth + 4,nHeight + 4,BORDER_COLOR);
      drawRectangle(mcArea,nLeft,nTop + MARGIN + HEADER_HEIGHT - 1,nWidth,nHeight - 3 * MARGIN - HEADER_HEIGHT - CONSOLE_HEIGHT + 2,LINE_COLOR);
      drawRectangle(mcArea,nLeft,nTop + MARGIN + HEADER_HEIGHT,nWidth,nHeight - 3 * MARGIN - HEADER_HEIGHT - CONSOLE_HEIGHT,!layout.isDark ? LIGHT_CHAT_COLOR : DARK_CHAT_COLOR);
      drawRectangle(mcArea,nLeft + MARGIN,nTop + nHeight - MARGIN - CONSOLE_HEIGHT,nInnerWidth,CONSOLE_HEIGHT,CONSOLE_COLOR);
      stopClicks(mcArea);
      this.drawArrow();
      this.drawBorders();
   }
   // Autour du jeu, la carte et la barre du bas débordent : du noir les cache, à la place de MASK, jusqu'aux bords de la fenêtre
   function drawBorders()
   {
      var layout = this._oLayout;
      var mcRoot = this.api.ui._parent;
      this._mcBorders.removeMovieClip();
      this._mcBorders = mcRoot.createEmptyMovieClip("_mcWidescreenBorders",mcRoot.getNextHighestDepth());
      if(layout.top < 0)
      {
         drawRectangle(this._mcBorders,0,layout.top - 2,Stage.width,2 - layout.top,0);
         drawRectangle(this._mcBorders,0,Stage.height,Stage.width,2 - layout.top,0);
      }
      var nFreeWidth = layout.windowWidth - Stage.width - layout.width;
      if(nFreeWidth > 1)
      {
         drawRectangle(this._mcBorders,!layout.isOnRight ? Stage.width : - nFreeWidth - 2,layout.top - 2,nFreeWidth + 2,layout.height + 4,0);
      }
      stopClicks(this._mcBorders);
   }
   // Sans ce gestionnaire, un clic irait à la carte
   static function stopClicks(mc)
   {
      mc.onPress = function()
      {
      };
      mc.useHandCursor = false;
   }
   // La flèche montre le côté où ira le panneau, comme dans le Retro
   function drawArrow()
   {
      var mcArrow = this._mcBackground.createEmptyMovieClip("_mcArrow",2);
      mcArrow._x = this.getArrowLeft();
      mcArrow._y = this._oLayout.top + MARGIN + (HEADER_HEIGHT - ARROW_SIZE) / 2;
      drawRectangle(mcArrow,0,0,ARROW_SIZE,ARROW_SIZE,CONSOLE_COLOR);
      var nTip = !this._oLayout.isOnRight ? ARROW_SIZE - 3 : 3;
      mcArrow.beginFill(ARROW_COLOR,100);
      mcArrow.moveTo(nTip,ARROW_SIZE / 2);
      mcArrow.lineTo(ARROW_SIZE - nTip,3);
      mcArrow.lineTo(ARROW_SIZE - nTip,ARROW_SIZE - 3);
      mcArrow.lineTo(nTip,ARROW_SIZE / 2);
      mcArrow.endFill();
      var ref = this;
      mcArrow.onRelease = function()
      {
         ref.changeSide();
      };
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
      drawRectangle(this._mcMap,0,0,area.width,area.height,MAP_COLOR);
      // La carte du symbole est centrée en (50, 50)
      this._mcMap.attachMovie("MiniMap","_mcMiniMap",1,{_x:area.width / 2 - 50,_y:area.height / 2 - 50,gapi:this.api.ui,wideArea:{width:area.width,height:area.height}});
      var mcMask = this._mcMap.createEmptyMovieClip("_mcMask",2);
      drawRectangle(mcMask,0,0,area.width,area.height,0);
      this._mcMap._mcMiniMap.setMask(mcMask);
   }
}
