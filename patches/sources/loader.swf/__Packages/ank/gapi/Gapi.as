class ank.gapi.Gapi extends ank.utils.QueueEmbedMovieClip
{
   var _eaUIComponentsInstances;
   var _mcLayer_Cursor;
   var _mcLayer_Popup;
   var _mcLayer_UI;
   var _mcLayer_UI_Top;
   var _mcLayer_UI_Ultimate;
   var _nLastSetCursorTimer;
   var _nScreenHeight;
   var sideArea;
   var _nScreenWidth;
   var _oAPI;
   var _oUIComponentsList;
   var _bScreenCovered;
   var _sLastAutoHideComponent;
   var createEmptyMovieClip;
   var dispatchEvent;
   var globalToLocal;
   var nPopupMenuCnt;
   var pmPopupMenu;
   static var MAX_DELAY_CURSOR = 250;
   // Grandes fenêtres derrière lesquelles Dofus Retro cache les personnages de la carte (option « Dissimuler les joueurs… »)
   static var WINDOW_SYMBOLS = {};
   static var COVERING_INSTANCES = {Craft:true,Storage:true,BigStoreSell:true,BigStoreBuy:true,SecureCraft:true,CrafterList:true,MapExplorer:true};
   static var CURSOR_MAX_SIZE = 40;
   static var CURSOR_CENTER = [-20,-20];
   static var DBLCLICK_DELAY = 250;
   var _oDragClipsList = null;
   var _oCursorData = null;
   var _oCursorAligment = null;
   function Gapi()
   {
      super();
      this.initialize();
   }
   function set api(oAPI)
   {
      this._oAPI = oAPI;
   }
   function get api()
   {
      return this._oAPI;
   }
   function get screenWidth()
   {
      return this._nScreenWidth != undefined ? this._nScreenWidth : Stage.width;
   }
   function get screenHeight()
   {
      return this._nScreenHeight != undefined ? this._nScreenHeight : Stage.height;
   }
   function clear()
   {
      this.createEmptyMovieClip("_mcLayer_UI",10).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["GAPI/UI"];
      this.createEmptyMovieClip("_mcLayer_UI_Top",20).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["GAPI/UITop"];
      this.createEmptyMovieClip("_mcLayer_UI_Ultimate",30).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["GAPI/UIUltimate"];
      this.createEmptyMovieClip("_mcLayer_Popup",40).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["GAPI/Popup"];
      this.createEmptyMovieClip("_mcLayer_Cursor",50).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["GAPI/Cursor"];
      this._oUIComponentsList = new Object();
      this._eaUIComponentsInstances = new ank.utils.ExtendedArray();
   }
   // Bords entre lesquels tient une infobulle ou un menu demandé en nX : ceux du jeu, étendus au panneau de l'affichage 16/9
   // quand la demande en vient
   function getMinX(nX)
   {
      return nX < 0 && this.sideArea != undefined ? this.sideArea.left : 0;
   }
   function getMaxX(nX)
   {
      return nX > this.screenWidth && this.sideArea != undefined ? this.sideArea.right : this.screenWidth;
   }
   function setScreenSize(nWidth, nHeight)
   {
      this._nScreenWidth = nWidth;
      this._nScreenHeight = nHeight;
   }
   function createPopupMenu(sStyleName)
   {
      var _loc3_ = this.pmPopupMenu;
      if(sStyleName == undefined)
      {
         sStyleName = "BrownPopupMenu";
      }
      if(this.nPopupMenuCnt == undefined)
      {
         this.nPopupMenuCnt = 0;
      }
      var _loc4_ = this.nPopupMenuCnt++;
      this.pmPopupMenu = ank.gapi.controls.PopupMenu(this._mcLayer_Popup.attachMovie("PopupMenu","_mcPopupMenu" + _loc4_,_loc4_,{styleName:sStyleName,gapi:this}));
      _loc3_.removeMovieClip();
      return this.pmPopupMenu;
   }
   function removePopupMenu()
   {
      this.pmPopupMenu.removeMovieClip();
   }
   function showFixedTooltip(sText, xORmc, y, oParams, sName)
   {
      if(sText == undefined)
      {
         return undefined;
      }
      var _loc8_;
      var _loc9_;
      var _loc7_;
      if(typeof xORmc == "movieclip")
      {
         _loc8_ = xORmc;
         _loc9_ = {x:_loc8_._x,y:_loc8_._y};
         _loc8_._parent.localToGlobal(_loc9_);
         _loc7_ = _loc9_.x;
         y += _loc9_.y;
      }
      else
      {
         _loc7_ = Number(xORmc);
      }
      var _loc10_;
      if(this._mcLayer_Popup["_mcToolTip" + sName] != undefined)
      {
         _loc10_ = this._mcLayer_Popup["_mcToolTip" + sName];
         _loc10_.params = oParams;
         _loc10_.x = _loc7_;
         _loc10_.y = y;
         _loc10_.text = sText;
      }
      else
      {
         this._mcLayer_Popup.attachMovie("ToolTip","_mcToolTip" + sName,this._mcLayer_Popup.getNextHighestDepth(),{text:sText,x:_loc7_,y:y,params:oParams,gapi:this});
      }
   }
   function showTooltip(sText, xORmc, y, oParams, sStyleName)
   {
      if(sText == undefined)
      {
         return undefined;
      }
      var _loc8_;
      var _loc9_;
      var _loc7_;
      if(typeof xORmc == "movieclip")
      {
         _loc8_ = xORmc;
         _loc9_ = {x:_loc8_._x,y:_loc8_._y};
         _loc8_._parent.localToGlobal(_loc9_);
         this.globalToLocal(_loc9_);
         _loc7_ = _loc9_.x;
         y += _loc9_.y;
      }
      else
      {
         _loc7_ = Number(xORmc);
      }
      var _loc10_;
      if(this._mcLayer_Popup._mcToolTip != undefined)
      {
         _loc10_ = this._mcLayer_Popup._mcToolTip;
         _loc10_.params = oParams;
         _loc10_.x = _loc7_;
         _loc10_.y = y;
         _loc10_.text = sText;
      }
      else
      {
         this._mcLayer_Popup.attachMovie("ToolTip","_mcToolTip",this._mcLayer_Popup.getNextHighestDepth(),{text:sText,x:_loc7_,y:y,params:oParams,gapi:this,styleName:sStyleName});
      }
   }
   function hideTooltip()
   {
      this._mcLayer_Popup._mcToolTip.removeMovieClip();
   }
   function setCursor(oData, oAlignment)
   {
      this._nLastSetCursorTimer = getTimer();
      this.removeCursor();
      if(oAlignment == undefined)
      {
         oAlignment = new Object();
      }
      oAlignment.width = oAlignment.width == undefined ? CURSOR_MAX_SIZE : oAlignment.width;
      oAlignment.height = oAlignment.height == undefined ? CURSOR_MAX_SIZE : oAlignment.height;
      oAlignment.x = oAlignment.x == undefined ? CURSOR_CENTER[0] : oAlignment.x;
      oAlignment.y = oAlignment.y == undefined ? CURSOR_CENTER[1] : oAlignment.y;
      var _loc4_ = ank.gapi.controls.Container(this._mcLayer_Cursor.attachMovie("Container","cursor1",10));
      _loc4_.setSize(oAlignment.width,oAlignment.height);
      _loc4_.move(oAlignment.x,oAlignment.y);
      _loc4_.contentData = oData;
      this._oCursorAligment = oAlignment;
      this._oCursorData = oData;
      this._mcLayer_Cursor.startDrag(true);
   }
   function setCursorForbidden(bForbidden, sCursorFile)
   {
      if(this.isCursorHidden())
      {
         return undefined;
      }
      if(bForbidden == undefined)
      {
         bForbidden = false;
      }
      var _loc4_;
      if(bForbidden)
      {
         if(this._mcLayer_Cursor.mcForbidden == undefined)
         {
            _loc4_ = this._mcLayer_Cursor.attachMovie("Loader","mcForbidden",20,{scaleContent:true});
            _loc4_.setSize(this._oCursorAligment.width,this._oCursorAligment.height);
            _loc4_.move(this._oCursorAligment.x,this._oCursorAligment.y);
            _loc4_.contentPath = sCursorFile;
         }
      }
      else
      {
         this._mcLayer_Cursor.mcForbidden.removeMovieClip();
      }
   }
   function getCursor()
   {
      return this._oCursorData;
   }
   function isCursorHidden()
   {
      return this._mcLayer_Cursor.cursor1 == undefined;
   }
   function removeCursor(bDispatchEvent)
   {
      this.hideCursor(bDispatchEvent);
      if(this._oCursorData == undefined)
      {
         return false;
      }
      delete this._oCursorData;
      return true;
   }
   function hideCursor(bDispatchEvent)
   {
      this.setCursorForbidden(false);
      this._mcLayer_Cursor.stopDrag();
      this._mcLayer_Cursor.cursor1.removeMovieClip();
      if(bDispatchEvent == true)
      {
         this.dispatchEvent({type:"removeCursor"});
      }
   }
   function unloadLastUIAutoHideComponent()
   {
      return this.unloadUIComponent(this._sLastAutoHideComponent);
   }
   function loadUIAutoHideComponent(sLink, sInstanceName, oComponentParams, oUIParams)
   {
      if(this._sLastAutoHideComponent != sLink)
      {
         this.unloadUIComponent(this._sLastAutoHideComponent);
      }
      this._sLastAutoHideComponent = sLink;
      return this.loadUIComponent(sLink,sInstanceName,oComponentParams,oUIParams);
   }
   function loadUIComponent(sLink, sInstanceName, oComponentParams, oUIParams)
   {
      var _loc6_;
      if(oUIParams.bForceLoad == undefined)
      {
         _loc6_ = false;
      }
      else
      {
         _loc6_ = oUIParams.bForceLoad;
      }
      var _loc7_;
      if(oUIParams.bStayIfPresent == undefined)
      {
         _loc7_ = false;
      }
      else
      {
         _loc7_ = oUIParams.bStayIfPresent;
      }
      var _loc8_;
      if(oUIParams.bAlwaysOnTop == undefined)
      {
         _loc8_ = false;
      }
      else
      {
         _loc8_ = oUIParams.bAlwaysOnTop;
      }
      var _loc9_;
      if(oUIParams.bUltimateOnTop == undefined)
      {
         _loc9_ = false;
      }
      else
      {
         _loc9_ = oUIParams.bUltimateOnTop;
      }
      if(sLink.substring(0,3) == "Ask")
      {
         _loc9_ = true;
      }
      var _loc10_;
      if(this._oUIComponentsList[sInstanceName] != undefined)
      {
         if(_loc7_)
         {
            _loc10_ = this._oUIComponentsList[sInstanceName];
            for(var k in oComponentParams)
            {
               _loc10_[k] = oComponentParams[k];
            }
            return null;
         }
         this.unloadUIComponent(sInstanceName);
         if(!_loc6_)
         {
            return null;
         }
      }
      if(oComponentParams == undefined)
      {
         oComponentParams = new Object();
      }
      oComponentParams.api = this._oAPI;
      oComponentParams.gapi = this;
      oComponentParams.instanceName = sInstanceName;
      var _loc11_;
      if(_loc8_)
      {
         _loc11_ = this._mcLayer_UI_Top;
      }
      else if(_loc9_)
      {
         _loc11_ = this._mcLayer_UI_Ultimate;
      }
      else
      {
         _loc11_ = this._mcLayer_UI;
      }
      // Une fenêtre reprise de Dofus Retro garde son nom et change de symbole (EMU129-140)
      var sSymbol = "UI_" + (WINDOW_SYMBOLS[sLink] == undefined ? sLink : WINDOW_SYMBOLS[sLink]);
      var _loc12_ = _loc11_.attachMovie(sSymbol,sInstanceName,_loc11_.getNextHighestDepth(),oComponentParams);
      this._oUIComponentsList[sInstanceName] = _loc12_;
      this._eaUIComponentsInstances.push({name:sInstanceName});
      if(COVERING_INSTANCES[sInstanceName])
      {
         this.refreshCoveredSprites();
      }
      return _loc12_;
   }
   function unloadUIComponent(sInstanceName)
   {
      var _loc3_ = this.getUIComponent(sInstanceName);
      delete this._oUIComponentsList[sInstanceName];
      var _loc4_ = this._eaUIComponentsInstances.findFirstItem("name",sInstanceName);
      if(_loc4_.index != -1)
      {
         this._eaUIComponentsInstances.removeItems(_loc4_.index,1);
      }
      if(_loc3_ == undefined)
      {
         return false;
      }
      _loc3_.destroy();
      Key.removeListener(_loc3_);
      this.api.kernel.KeyManager.removeShortcutsListener(_loc3_);
      this.api.kernel.KeyManager.removeKeysListener(_loc3_);
      _loc3_.removeMovieClip();
      if(this._bScreenCovered)
      {
         this.refreshCoveredSprites();
      }
      return true;
   }
   function refreshCoveredSprites()
   {
      this._bScreenCovered = this.isScreenCovered();
      this.api.gfx.spritesVisibility.refreshSprites();
   }
   function isScreenCovered()
   {
      for(var name in COVERING_INSTANCES)
      {
         if(this._oUIComponentsList[name] != undefined)
         {
            return true;
         }
      }
      return false;
   }
   function getUIComponent(sInstanceName)
   {
      var _loc3_ = this._mcLayer_UI[sInstanceName];
      if(_loc3_ == undefined)
      {
         _loc3_ = this._mcLayer_UI_Top[sInstanceName];
      }
      if(_loc3_ == undefined)
      {
         _loc3_ = this._mcLayer_UI_Ultimate[sInstanceName];
      }
      if(_loc3_ == undefined)
      {
         return null;
      }
      return _loc3_;
   }
   // Fenêtre qui contient ce clip
   function getComponentAround(mcChild)
   {
      while(mcChild != undefined)
      {
         var mcLayer = mcChild._parent;
         if(mcLayer == this._mcLayer_UI || (mcLayer == this._mcLayer_UI_Top || mcLayer == this._mcLayer_UI_Ultimate))
         {
            return mcChild;
         }
         mcChild = mcLayer;
      }
      return undefined;
   }
   function callCloseOnLastUI(nIndex)
   {
      if(nIndex == undefined)
      {
         nIndex = this._eaUIComponentsInstances.length - 1;
      }
      if(nIndex < 0)
      {
         return false;
      }
      if(_global.isNaN(nIndex))
      {
         return false;
      }
      var _loc3_ = this.getUIComponent(this._eaUIComponentsInstances[nIndex].name);
      if(_loc3_.callClose() == true)
      {
         return true;
      }
      return this.callCloseOnLastUI(nIndex - 1);
   }
   function initialize()
   {
      this.clear();
      ank.gapi.styles.StylesManager.loadStylePackage(ank.gapi.styles.DefaultStylePackage);
      mx.events.EventDispatcher.initialize(this);
   }
   function addDragClip()
   {
   }
   function removeDragClip()
   {
   }
   function onMouseUp()
   {
      if(this._oCursorData == undefined)
      {
         return undefined;
      }
      var _loc2_ = getTimer() - this._nLastSetCursorTimer;
      if(_global.isNaN(_loc2_))
      {
         return undefined;
      }
      var _loc3_ = this.getDropContainer();
      if(_loc2_ < MAX_DELAY_CURSOR && !this.acceptsDrop(_loc3_))
      {
         // Lâché aussitôt, sans case dessous : l'objet reste à la souris jusqu'au clic suivant
         return undefined;
      }
      this.addToQueue({object:this,method:this.finishDrop,params:[_loc3_,this._oCursorData,getTimer()]});
      this.hideCursor(true);
   }
   function acceptsDrop(oContainer)
   {
      return oContainer != undefined && oContainer._name != undefined && oContainer._bDragAndDrop && oContainer._bEnabled;
   }
   // L'objet est oublié une fois lâché, même refusé par la case : sinon chaque clic suivant le lâchait encore, et
   // la fenêtre d'erreur du refus revenait sans fin (EMU129-128).
   function finishDrop(oContainer, oCursorData, nReleaseTime)
   {
      this.dropOnContainer(oContainer,oCursorData,nReleaseTime);
      if(this._oCursorData == oCursorData && this.isCursorHidden())
      {
         delete this._oCursorData;
      }
   }
   // Case (Container) sous la souris au moment où l'objet traîné est lâché.
   function getDropContainer()
   {
      var _loc2_ = this.resolveDropTarget(this._mcLayer_Cursor._droptarget);
      var cContainer;
      // Jusqu'à la fenêtre qui reçoit l'objet, sans chercher dans celles qu'elle recouvre
      while(_loc2_ != undefined && (_loc2_ != this && _loc2_._parent != this))
      {
         if(_loc2_ instanceof ank.gapi.controls.Container)
         {
            return _loc2_;
         }
         cContainer = this.findContainerUnderMouse(_loc2_,2);
         if(cContainer != undefined)
         {
            return cContainer;
         }
         _loc2_ = _loc2_._parent;
      }
      return undefined;
   }
   // Sous Ruffle, _droptarget peut désigner un clip posé sur la case : le masque du sac, ou un bouton voisin plus
   // grand que son dessin (dernière colonne de la barre). La case est alors cherchée d'après la souris.
   function findContainerUnderMouse(mcParent, nDepth)
   {
      for(var k in mcParent)
      {
         var mcChild = mcParent[k];
         if(typeof mcChild != "movieclip" || (mcChild._parent != mcParent || !mcChild._visible))
         {
            continue;
         }
         if(mcChild instanceof ank.gapi.controls.Container)
         {
            if(this.acceptsDrop(mcChild) && (mcChild._xmouse >= 0 && mcChild._xmouse < mcChild.width && (mcChild._ymouse >= 0 && mcChild._ymouse < mcChild.height)))
            {
               return mcChild;
            }
         }
         else if(nDepth > 1)
         {
            var cFound = this.findContainerUnderMouse(mcChild,nDepth - 1);
            if(cFound != undefined)
            {
               return cFound;
            }
         }
      }
      return undefined;
   }
   // _droptarget donne un chemin à barres obliques depuis la vraie racine du lecteur. À 60 images/s, le jeu
   // tourne dans un clip de preloader60.swf avec _lockroot : eval() part alors de ce clip et ne trouve plus
   // rien, et aucun dépôt n'arrivait (sorts et objets impossibles à placer, EMU129-122). On suit donc le
   // chemin nous-mêmes depuis le niveau indiqué.
   function resolveDropTarget(sPath)
   {
      if(sPath == undefined || sPath.length == 0)
      {
         return undefined;
      }
      var _loc3_ = sPath.split("/");
      var _loc4_ = _loc3_[0].length != 0 ? eval(_loc3_[0]) : _level0;
      var _loc5_ = 1;
      while(_loc5_ < _loc3_.length && _loc4_ != undefined)
      {
         if(_loc3_[_loc5_].length != 0)
         {
            _loc4_ = _loc4_[_loc3_[_loc5_]];
         }
         _loc5_ = _loc5_ + 1;
      }
      return _loc4_;
   }
   // Sous Flash, la case reçoit le relâchement du clic (trackAsMenu) et envoie elle-même « drop ».
   // Ruffle ne gère pas trackAsMenu sur un MovieClip : seul l'objet cliqué au départ reçoit le relâchement,
   // et la case visée ne voyait jamais le dépôt (sorts, objets dans la barre ou l'inventaire). On l'envoie donc
   // ici, à l'image suivante, si la case ne l'a pas déjà fait.
   function dropOnContainer(oContainer, oCursorData, nReleaseTime)
   {
      if(this._oCursorData != oCursorData)
      {
         return undefined;
      }
      if(!this.acceptsDrop(oContainer))
      {
         return undefined;
      }
      if(oContainer._nLastClickTime != undefined && Math.abs(oContainer._nLastClickTime - nReleaseTime) < 200)
      {
         return undefined;
      }
      oContainer._sLastMouseAction = "Release";
      oContainer._nLastClickTime = nReleaseTime;
      oContainer.dispatchEvent({type:"drop"});
   }
}
