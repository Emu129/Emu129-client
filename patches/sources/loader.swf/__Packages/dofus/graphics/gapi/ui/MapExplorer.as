class dofus.graphics.gapi.ui.MapExplorer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnCenterOnMe;
   var _btnClose;
   var _btnDungeon;
   var _btnMove;
   var _btnSelect;
   var _btnZoomMinous;
   var _btnZoomPlus;
   var _aHintClusters;
   // Cases à colorier, demandées par l'encyclopédie (EMU129-147), et le monde où elles sont
   var _aHighlightedMaps;
   var _nHighlightedSuperArea;
   // Où ouvrir la carte quand ces cases sont dans un autre monde que le joueur
   var _oInitialPosition;
   var _nOverSubareaID;
   var _dmMap;
   var _lblArea;
   var _lblAreaName;
   var _lblHints;
   var _lblZoom;
   var _mcFilter0;
   var _mcFilterPlacer;
   var _mcTriangleE;
   var _mcTriangleN;
   var _mcTriangleNE;
   var _mcTriangleNW;
   var _mcTriangleS;
   var _mcTriangleSE;
   var _mcTriangleSW;
   var _mcTriangleW;
   var _mnMap;
   var _sPointer;
   var _vsZoom;
   var _winBg;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var label;
   var setMovieClipTransform;
   var unloadThis;
   static var CLASS_NAME = "MapExplorer";
   static var OVER_TRIANGLE_TRANSFORM = {ra:0,rb:255,ga:0,gb:102,ba:0,bb:0};
   static var OUT_TRIANGLE_TRANSFORM = {ra:0,rb:184,ga:0,gb:177,ba:0,bb:143};
   static var DIRECTIONS = new Array("NW","N","NE","W","E","SW","S","SE");
   static var FILTER_CONQUEST_ID = 5;
   // La grille prend la place 0, que la lang laisse libre dans les catégories de repères
   static var FILTER_GRID_ID = 0;
   static var HIGHLIGHT_COLOR = 2913791;
   static var HIGHLIGHT_ALPHA = 30;
   static var HIGHLIGHT_ZOOM = 40;
   function MapExplorer()
   {
      super();
   }
   function set mapID(nMapID)
   {
      this._dmMap = new dofus.datacenter.DofusMap(nMapID);
   }
   function set pointer(sPointer)
   {
      this._sPointer = sPointer;
   }
   function get dungeonID()
   {
      return Number(this.api.lang.getMapText(this.api.datacenter.Map.id).d);
   }
   // En donjon, un bouton fait passer du plan du donjon à la carte du monde
   function get isDungeonMapDisplayed()
   {
      return this._btnDungeon.selected == true;
   }
   function get dungeonCurrentMap()
   {
      return this.dungeon.m[this.api.datacenter.Map.id];
   }
   function get dungeon()
   {
      return this.api.lang.getDungeonText(this.dungeonID);
   }
   function multipleSelect(aCoords)
   {
      this._mnMap.clear("highlight");
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      for(var k in aCoords)
      {
         _loc3_ = aCoords[k];
         if(_loc3_ != undefined)
         {
            _loc4_ = _loc3_.type;
            _loc5_ = _loc3_.x;
            _loc6_ = _loc3_.y;
            _loc7_ = _loc3_.mapID;
            _loc8_ = _loc3_.label;
            _loc9_ = Number(this.api.lang.getMapText(_loc7_).d);
            if(_loc9_ == this.dungeonID || !this.isDungeonMapDisplayed)
            {
               if(this.isDungeonMapDisplayed)
               {
                  _loc10_ = this.dungeon.m[_loc7_];
                  _loc11_ = this.dungeonCurrentMap;
                  if(_loc11_.z != _loc10_.z)
                  {
                     continue;
                  }
                  _loc5_ = _loc10_.x;
                  _loc6_ = _loc10_.y;
               }
               switch(_loc4_)
               {
                  case 1:
                     _loc12_ = dofus.Constants.FLAG_MAP_PHOENIX;
                     break;
                  case 2:
                     _loc12_ = dofus.Constants.FLAG_MAP_GROUP;
                     _loc8_ = "[" + _loc5_ + ", " + _loc6_ + "] " + _global.API.ui.getUIComponent("Party").getMemberById(aCoords[k].playerID).name;
                     if(_loc8_ != undefined)
                     {
                        break;
                     }
                     delete aCoords[k];
                     continue;
                  case 3:
                     _loc12_ = dofus.Constants.FLAG_MAP_SEEK;
                     _loc8_ = "[" + _loc5_ + ", " + _loc6_ + "] " + aCoords[k].playerName;
                     break;
                  default:
                     _loc12_ = dofus.Constants.FLAG_MAP_OTHERS;
               }
               _loc13_ = this._mnMap.addXtraClip("UI_MapExplorerFlag","highlight",_loc5_,_loc6_,_loc12_,100,false,true);
               if(_loc8_ != undefined)
               {
                  _loc13_.label = _loc13_.label == undefined ? _loc8_ : _loc13_.label + "\n" + _loc8_;
                  _loc13_.gapi = this.gapi;
                  _loc13_.onRollOver = function()
                  {
                     this.gapi.showTooltip(this.label,this,10);
                  };
                  _loc13_.onRollOut = function()
                  {
                     this.gapi.hideTooltip();
                  };
               }
            }
         }
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.api.gfx._visible = false;
      ank.utils.MouseEvents.addListener(this);
      this.gapi.removeCursor(true);
   }
   function destroy()
   {
      if(!this.isDungeonMapDisplayed && this._aHighlightedMaps == undefined)
      {
         this.api.datacenter.Basics.mapExplorer_zoom = this._mnMap.zoom;
      }
      this.clearHintClusters();
      this.gapi.hideTooltip();
      this.gapi.removeCursor(true);
      this.api.gfx._visible = true;
      this.api.network.Conquest.worldInfosLeave();
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.layoutContent});
      this._lblArea._visible = false;
   }
   function initTexts()
   {
      this._winBg.title = this.api.lang.getText("WORLD_MAP");
      this._lblZoom.text = this.api.lang.getText("ZOOM");
      this._lblHints.text = this.api.lang.getText("HINTS_FILTER");
   }
   function layoutContent()
   {
      var bWorldMap = !this.isDungeonMapDisplayed;
      this._lblHints._visible = bWorldMap;
      this._mnMap.showGrid = bWorldMap && this.api.datacenter.Basics.mapExplorer_grid;
      var aCategories = this.api.lang.getHintsCategories();
      aCategories[FILTER_GRID_ID] = {n:this.api.lang.getText("OPTION_GRID"),c:"Yellow"};
      var aFilters = this.api.kernel.OptionsManager.getOption("MapFilters");
      var nX = this._mcFilterPlacer._x;
      var i = 0;
      while(i < aCategories.length)
      {
         if(aCategories[i] != undefined)
         {
            if(this["_mcFilter" + i] == undefined)
            {
               this.createFilterButton(i,nX,aCategories[i].c);
            }
            this["_mcFilter" + i]._visible = bWorldMap;
            nX += 17;
            if(bWorldMap && i != FILTER_GRID_ID)
            {
               this.showHintsCategory(i,aFilters[i] == 1);
            }
         }
         i = i + 1;
      }
      this._mcFilter0.selected = this.api.datacenter.Basics.mapExplorer_grid;
   }
   function createFilterButton(nCategoryID, nX, sColor)
   {
      var oParams = {_x:nX,_y:this._mcFilterPlacer._y,backgroundDown:"ButtonCheckDown",backgroundUp:"ButtonCheckUp",styleName:sColor + "MapHintCheckButton",toggle:true,selected:false,enabled:true};
      var btnFilter = ank.gapi.controls.Button(this.attachMovie("Button","_mcFilter" + nCategoryID,this.getNextHighestDepth(),oParams));
      btnFilter.setSize(12,12);
      btnFilter.addEventListener("click",this);
      btnFilter.addEventListener("over",this);
      btnFilter.addEventListener("out",this);
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnZoomPlus.addEventListener("click",this);
      this._btnZoomMinous.addEventListener("click",this);
      this._btnMove.addEventListener("click",this);
      this._btnSelect.addEventListener("click",this);
      this._btnCenterOnMe.addEventListener("click",this);
      this._btnDungeon.addEventListener("click",this);
      this._btnDungeon.addEventListener("over",this);
      this._btnDungeon.addEventListener("out",this);
      this._btnZoomPlus.addEventListener("over",this);
      this._btnZoomMinous.addEventListener("over",this);
      this._btnMove.addEventListener("over",this);
      this._btnSelect.addEventListener("over",this);
      this._btnCenterOnMe.addEventListener("over",this);
      this._btnZoomPlus.addEventListener("out",this);
      this._btnZoomMinous.addEventListener("out",this);
      this._btnMove.addEventListener("out",this);
      this._btnSelect.addEventListener("out",this);
      this._btnCenterOnMe.addEventListener("out",this);
      this._mnMap.addEventListener("overMap",this);
      this._mnMap.addEventListener("outMap",this);
      this._mnMap.addEventListener("over",this);
      this._mnMap.addEventListener("out",this);
      this._mnMap.addEventListener("zoom",this);
      this._mnMap.addEventListener("select",this);
      this._mnMap.addEventListener("xtraLayerLoad",this);
      this._mnMap.addEventListener("xtraLayersLoaded",this);
      if(this.api.datacenter.Player.isAuthorized)
      {
         this._mnMap.addEventListener("doubleClick",this);
      }
      this._vsZoom.addEventListener("change",this);
      this.api.datacenter.Conquest.addEventListener("worldDataChanged",this);
   }
   function initData()
   {
      this.api.network.Conquest.worldInfosJoin();
      this._btnDungeon.enabled = this.dungeon != undefined;
      // Ouverte pour montrer une carte précise, la fenêtre montre toujours le monde
      if(this.dungeon != undefined && this._dmMap == undefined && this._aHighlightedMaps == undefined)
      {
         this._btnDungeon.selected = true;
         this.initDungeonMap();
      }
      else
      {
         this.initWorldMap();
      }
   }
   function initWorldMap()
   {
      if(this._dmMap == undefined)
      {
         this._dmMap = this.api.datacenter.Map;
      }
      this._lblArea._visible = false;
      if(this._aHighlightedMaps != undefined)
      {
         this.showHighlightedMaps();
         return undefined;
      }
      this.showMapSuperArea(this.displayedSuperArea);
      this._mnMap.zoom = this.api.datacenter.Basics.mapExplorer_zoom;
   }
   function get displayedSuperArea()
   {
      return this._aHighlightedMaps == undefined ? this._dmMap.superarea : this._nHighlightedSuperArea;
   }
   // Clic droit sur un territoire : ses monstres
   function onRightClick()
   {
      if(this._nOverSubareaID == undefined)
      {
         return false;
      }
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(this.api.lang.getMapSubAreaName(this._nOverSubareaID));
      oMenu.addItem(this.api.lang.getText("ENCYCLOPEDIA_BESTIARY"),dofus.graphics.gapi.ui.Encyclopedia,dofus.graphics.gapi.ui.Encyclopedia.openForSubarea,[this._nOverSubareaID]);
      oMenu.show(_root._xmouse,_root._ymouse);
      return true;
   }
   function showHighlightedMaps()
   {
      this._mnMap.zoom = HIGHLIGHT_ZOOM;
      this.showMapSuperArea(this._nHighlightedSuperArea);
      this._mnMap.highlightMaps("highlightedMaps",this._aHighlightedMaps,HIGHLIGHT_COLOR,HIGHLIGHT_ALPHA);
      if(this._oInitialPosition != undefined)
      {
         this._mnMap.clear("rectangle");
         this._mnMap.setMapPosition(this._oInitialPosition.x,this._oInitialPosition.y);
      }
   }
   function showMapSuperArea(nSuperAreaID)
   {
      if(nSuperAreaID == undefined)
      {
         return undefined;
      }
      this._mnMap.contentPath = dofus.Constants.LOCAL_MAPS_PATH + nSuperAreaID + ".swf";
      this.clearHintClusters();
      this._mnMap.clear();
      this._mnMap.setMapPosition(this._dmMap.x,this._dmMap.y);
      var _loc3_ = this.api.datacenter.Map;
      this._mnMap.addXtraClip("UI_MapExplorerSelectRectangle","rectangle",_loc3_.x,_loc3_.y,dofus.Constants.MAP_CURRENT_POSITION,50);
      if(this._dmMap != _loc3_)
      {
         this._mnMap.addXtraClip("UI_MapExplorerSelectRectangle","rectangle",this._dmMap.x,this._dmMap.y,dofus.Constants.MAP_WAYPOINT_POSITION,50);
      }
      if(this.api.datacenter.Basics.banner_targetCoords != undefined)
      {
         this._mnMap.addXtraClip("UI_MapExplorerFlag","flag",this.api.datacenter.Basics.banner_targetCoords[0],this.api.datacenter.Basics.banner_targetCoords[1],255);
      }
      if(this.api.datacenter.Basics.aks_infos_highlightCoords != undefined)
      {
         this.multipleSelect(this.api.datacenter.Basics.aks_infos_highlightCoords);
      }
   }
   function hideArrows(bHide)
   {
      this._mcTriangleSE._visible = !bHide;
      this._mcTriangleS._visible = !bHide;
      this._mcTriangleSW._visible = !bHide;
      this._mcTriangleE._visible = !bHide;
      this._mcTriangleW._visible = !bHide;
      this._mcTriangleNE._visible = !bHide;
      this._mcTriangleN._visible = !bHide;
      this._mcTriangleNW._visible = !bHide;
   }
   function setMapFilter(nCategoryID, bEnabled)
   {
      var aFilters = this.api.kernel.OptionsManager.getOption("MapFilters");
      aFilters[nCategoryID] = !bEnabled ? 0 : 1;
      this.api.kernel.OptionsManager.setOption("MapFilters",aFilters);
   }
   function showHintsCategory(nCategoryID, bShow)
   {
      this["_mcFilter" + nCategoryID].selected = bShow;
      var sLayer = "hints" + nCategoryID;
      if(bShow)
      {
         this._mnMap.loadXtraLayer(dofus.Constants.MAP_HINTS_FILE,sLayer);
      }
      else
      {
         this.clearHintClusters();
         this._mnMap.clear(sLayer);
         this.rebuildHintClusters();
      }
   }
   function drawHintsOnCategoryLayer(nCategoryID)
   {
      var sLayer = "hints" + nCategoryID;
      var aHints = nCategoryID != FILTER_CONQUEST_ID ? this.api.lang.getHintsByCategory(nCategoryID) : dofus.datacenter.Hint.getPrismHints();
      var i = 0;
      while(i < aHints.length)
      {
         var oHint = new dofus.datacenter.Hint(aHints[i]);
         if(oHint.superAreaID == this.displayedSuperArea && oHint.y != undefined)
         {
            this._mnMap.addXtraClip(oHint.gfx,sLayer,oHint.x,oHint.y).oHint = oHint;
         }
         i = i + 1;
      }
   }
   function clearHintClusters()
   {
      dofus.graphics.gapi.controls.HintCluster.destroyAll(this._aHintClusters);
      this._aHintClusters = [];
   }
   // Un seul point de survol par case, pour tous ses repères
   function rebuildHintClusters()
   {
      this.clearHintClusters();
      if(this.isDungeonMapDisplayed)
      {
         return undefined;
      }
      var aHints = [];
      var i = 1;
      while(i < this.api.lang.getHintsCategories().length)
      {
         dofus.graphics.gapi.controls.HintCluster.collect(this._mnMap.getXtraLayer("hints" + i),aHints);
         i = i + 1;
      }
      var oCells = dofus.graphics.gapi.controls.HintCluster.groupByCell(aHints);
      for(var sCell in oCells)
      {
         var oHint = oCells[sCell][0].oHint;
         var mcTarget = this._mnMap.createXtraClip("hintClusters",oHint.x,oHint.y);
         this._aHintClusters.push(new dofus.graphics.gapi.controls.HintCluster(this.gapi,oCells[sCell],mcTarget,this._mnMap.wPage,this._mnMap.hPage));
      }
   }
   function initDungeonMap()
   {
      this._lblAreaName.text = "";
      this._lblArea.text = this.dungeon.n;
      this._lblArea._visible = true;
      this._mnMap.contentPath = "";
      this.clearHintClusters();
      this._mnMap.clear();
      this._mnMap.createXtraLayer("dungeonParchment");
      this._mnMap.createXtraLayer("dungeonMap");
      this._mnMap.createXtraLayer("highlight");
      var _loc4_ = this.dungeon.m;
      var _loc5_ = this.dungeonCurrentMap;
      var _loc6_;
      var _loc7_;
      for(var a in _loc4_)
      {
         _loc6_ = _loc4_[a];
         if(_loc5_.z == _loc6_.z)
         {
            _loc7_ = this._mnMap.addXtraClip("UI_MapExplorerRectangle","dungeonMap",_loc6_.x,_loc6_.y);
            if(_loc6_.n != undefined)
            {
               _loc7_.label = "[" + _loc6_.x + ", " + _loc6_.y + "] " + _loc6_.n;
               _loc7_.gapi = this.gapi;
               _loc7_.onRollOver = function()
               {
                  this.gapi.showTooltip(this.label,this,-20);
               };
               _loc7_.onRollOut = function()
               {
                  this.gapi.hideTooltip();
               };
            }
         }
      }
      var _loc8_ = this.dungeonCurrentMap;
      this._mnMap.addXtraClip("UI_MapExplorerSelectRectangle","dungeonMap",_loc8_.x,_loc8_.y,dofus.Constants.MAP_CURRENT_POSITION,50);
      this._mnMap.setMapPosition(_loc8_.x,_loc8_.y);
      this._mnMap.loadXtraLayer(dofus.Constants.MAP_HINTS_FILE,"dungeonHints");
      this._mnMap.loadXtraLayer(dofus.Constants.LOCAL_MAPS_PATH + "dungeon.swf","dungeonParchment");
   }
   function initDungeonParchment()
   {
      var _loc2_ = this._mnMap.getXtraLayer("dungeonParchment");
      var _loc3_ = this._mnMap.getXtraLayer("dungeonMap");
      var _loc4_ = _loc3_._width;
      var _loc5_ = _loc3_._height;
      var _loc6_ = _loc2_.view._x;
      var _loc7_ = _loc2_.view._y;
      var _loc8_ = _loc2_.view._width;
      var _loc9_ = _loc2_.view._height;
      var _loc10_ = 100;
      var _loc11_;
      var _loc12_;
      if(_loc4_ > _loc8_ || _loc5_ > _loc9_)
      {
         _loc11_ = _loc8_ / _loc4_;
         _loc12_ = _loc9_ / _loc5_;
         if(_loc12_ > _loc11_)
         {
            _loc10_ = 100 * _loc4_ / _loc8_;
         }
         else
         {
            _loc10_ = 100 * _loc5_ / _loc9_;
         }
         _loc2_._yscale = _loc10_;
         _loc2_._xscale = _loc10_;
      }
      var _loc13_ = _loc6_ * _loc10_ / 100 + (_loc8_ * _loc10_ / 100 - _loc4_) / 2;
      var _loc14_ = _loc7_ * _loc10_ / 100 + (_loc9_ * _loc10_ / 100 - _loc5_) / 2;
      _loc2_.parchment._x = (- _loc13_) * 100 / _loc10_;
      _loc2_.parchment._y = (- _loc14_) * 100 / _loc10_;
      var _loc15_ = _loc2_._parent._xscale;
      var _loc16_ = _loc2_._width * _loc10_ / 100 * _loc15_ / 100;
      var _loc17_ = _loc2_._height * _loc10_ / 100 * _loc15_ / 100;
      var _loc18_ = this._mnMap._width;
      var _loc19_ = this._mnMap._height;
      if(_loc16_ > _loc17_)
      {
         this._mnMap.zoom = this._mnMap.zoom * _loc18_ / _loc16_;
      }
      else
      {
         this._mnMap.zoom = this._mnMap.zoom * _loc19_ / _loc17_;
      }
      this._mnMap.setMapPosition(this.dungeonCurrentMap.x,this.dungeonCurrentMap.y);
   }
   function drawHintsDungeon()
   {
      var _loc2_ = this.dungeon.m;
      var _loc3_;
      var _loc4_;
      for(var a in _loc2_)
      {
         _loc3_ = _loc2_[a];
         if(_loc3_.i != undefined)
         {
            _loc4_ = this._mnMap.addXtraClip(_loc3_.i,"dungeonHints",_loc3_.x,_loc3_.y,undefined,undefined,true);
            if(_loc3_.n != undefined)
            {
               _loc4_.label = "[" + _loc3_.x + ", " + _loc3_.y + "] " + _loc3_.n;
               _loc4_.gapi = this.gapi;
               _loc4_.onRollOver = function()
               {
                  this.gapi.showTooltip(this.label,this,-20);
               };
               _loc4_.onRollOut = function()
               {
                  this.gapi.hideTooltip();
               };
            }
         }
      }
   }
   function onMouseWheel(nIncrement, mcTarget)
   {
      if(mcTarget._target.indexOf("_mnMap",0) != -1)
      {
         this._mnMap.zoom += nIncrement >= 0 ? 5 : -5;
      }
   }
   function click(oEvent)
   {
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      switch(oEvent.target._name)
      {
         case "_btnClose":
            this.callClose();
            return;
         case "_btnZoomPlus":
            this.api.sounds.events.onMapButtonClick();
            this._mnMap.interactionMode = "zoom+";
            this._btnZoomMinous.selected = false;
            this._btnMove.selected = false;
            this._btnSelect.selected = false;
            this._btnZoomPlus.enabled = false;
            this._btnZoomMinous.enabled = true;
            this._btnMove.enabled = true;
            this._btnSelect.enabled = true;
            this.hideArrows(true);
            return;
         case "_btnZoomMinous":
            this.api.sounds.events.onMapButtonClick();
            this._mnMap.interactionMode = "zoom-";
            this._btnZoomPlus.selected = false;
            this._btnMove.selected = false;
            this._btnSelect.selected = false;
            this._btnZoomPlus.enabled = true;
            this._btnZoomMinous.enabled = false;
            this._btnMove.enabled = true;
            this._btnSelect.enabled = true;
            this.hideArrows(true);
            return;
         case "_btnMove":
            this.api.sounds.events.onMapButtonClick();
            this._mnMap.interactionMode = "move";
            this._btnZoomMinous.selected = false;
            this._btnZoomPlus.selected = false;
            this._btnSelect.selected = false;
            this._btnZoomPlus.enabled = true;
            this._btnZoomMinous.enabled = true;
            this._btnMove.enabled = false;
            this._btnSelect.enabled = true;
            this.hideArrows(false);
            return;
         case "_btnSelect":
            this.api.sounds.events.onMapButtonClick();
            this._mnMap.interactionMode = "select";
            this._btnZoomMinous.selected = false;
            this._btnZoomPlus.selected = false;
            this._btnMove.selected = false;
            this._btnZoomPlus.enabled = true;
            this._btnZoomMinous.enabled = true;
            this._btnMove.enabled = true;
            this._btnSelect.enabled = false;
            this.hideArrows(true);
            return;
         case "_btnCenterOnMe":
            if(this.isDungeonMapDisplayed)
            {
               _loc3_ = this.dungeonCurrentMap;
               this._mnMap.setMapPosition(_loc3_.x,_loc3_.y);
            }
            else
            {
               this._mnMap.setMapPosition(this.api.datacenter.Map.x,this.api.datacenter.Map.y);
            }
            return;
         case "_btnDungeon":
            this.api.sounds.events.onMapButtonClick();
            if(this.isDungeonMapDisplayed)
            {
               this.api.datacenter.Basics.mapExplorer_zoom = this._mnMap.zoom;
               this.initDungeonMap();
            }
            else
            {
               this.initWorldMap();
            }
            this.layoutContent();
            return;
         default:
            _loc4_ = oEvent.target._name;
            _loc5_ = Number(_loc4_.substr(9,_loc4_.length));
            if(_loc5_ != FILTER_GRID_ID)
            {
               var bShow = !this.api.kernel.OptionsManager.getOption("MapFilters")[_loc5_];
               this.setMapFilter(_loc5_,bShow);
               this.showHintsCategory(_loc5_,bShow);
               this.api.ui.getUIComponent("Banner").illustration.updateHints();
            }
            else
            {
               _loc6_ = !this.api.datacenter.Basics.mapExplorer_grid;
               this.api.datacenter.Basics.mapExplorer_grid = _loc6_;
               this._mnMap.showGrid = _loc6_;
            }
            return;
      }
   }
   function over(oEvent)
   {
      var _loc3_;
      var _loc4_;
      switch(oEvent.target)
      {
         case this._mnMap:
            _loc3_ = oEvent.target._name.substr(4);
            this.setMovieClipTransform(this["_mcTriangle" + _loc3_],OVER_TRIANGLE_TRANSFORM);
            return;
         case this._btnZoomPlus:
            this.gapi.showTooltip(this.api.lang.getText("MAP_EXPLORER_ZOOM_PLUS"),oEvent.target,-20);
            return;
         case this._btnZoomMinous:
            this.gapi.showTooltip(this.api.lang.getText("MAP_EXPLORER_ZOOM_MINOUS"),oEvent.target,-20);
            return;
         case this._btnMove:
            this.gapi.showTooltip(this.api.lang.getText("MAP_EXPLORER_MOVE"),oEvent.target,-20);
            return;
         case this._btnSelect:
            this.gapi.showTooltip(this.api.lang.getText("MAP_EXPLORER_SELECT"),oEvent.target,-20);
            return;
         case this._btnCenterOnMe:
            this.gapi.showTooltip(this.api.lang.getText("MAP_EXPLORER_CENTER"),oEvent.target,-20);
            return;
         case this._btnDungeon:
            this.gapi.showTooltip(this.api.lang.getText("MAP_EXPLORER_DUNGEON"),oEvent.target,-20);
            return;
         default:
            _loc4_ = oEvent.target._name;
            this.gapi.showTooltip(this.api.lang.getHintsCategory(Number(_loc4_.substr(9,_loc4_.length))).n,oEvent.target,-20);
            return;
      }
   }
   function out(oEvent)
   {
      var _loc0_;
      var _loc3_;
      if((_loc0_ = oEvent.target) !== this._mnMap)
      {
         this.gapi.hideTooltip();
      }
      else
      {
         _loc3_ = 0;
         while(_loc3_ < DIRECTIONS.length)
         {
            this.setMovieClipTransform(this["_mcTriangle" + DIRECTIONS[_loc3_]],OUT_TRIANGLE_TRANSFORM);
            _loc3_ = _loc3_ + 1;
         }
      }
   }
   function change(oEvent)
   {
      this._mnMap.zoom = oEvent.target.value;
   }
   function zoom(oEvent)
   {
      this._vsZoom.value = oEvent.target.zoom;
   }
   function select(oEvent)
   {
      this.api.sounds.events.onMapFlag();
      var _loc3_ = oEvent.coordinates;
      this._mnMap.clear("flag");
      if(this.api.kernel.GameManager.updateCompass(_loc3_.x,_loc3_.y,false))
      {
         this._mnMap.addXtraClip("UI_MapExplorerFlag","flag",_loc3_.x,_loc3_.y,255);
      }
   }
   function overMap(oEvent)
   {
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      if(!this.isDungeonMapDisplayed)
      {
         _loc3_ = this.api.kernel.AreasManager.getAreaIDFromCoordinates(oEvent.coordinates.x,oEvent.coordinates.y,this.displayedSuperArea);
         _loc4_ = this.api.kernel.AreasManager.getSubAreaIDFromCoordinates(oEvent.coordinates.x,oEvent.coordinates.y,this.displayedSuperArea);
         this._nOverSubareaID = _loc4_;
         if(_loc4_ != undefined)
         {
            var sArea = this.api.lang.getMapAreaText(_loc3_).n;
            _loc5_ = this.api.lang.getMapSubAreaName(_loc4_);
            _loc6_ = dofus.datacenter.Subarea(this.api.datacenter.Subareas.getItemAt(_loc4_));
            if(_loc6_ != undefined)
            {
               _loc7_ = _loc6_.color;
               _loc8_ = _loc5_ + " - " + _loc6_.alignment.name;
            }
            else
            {
               _loc7_ = dofus.Constants.AREA_NO_ALIGNMENT_COLOR;
               _loc8_ = _loc5_ != sArea ? _loc5_ : "";
            }
            this._lblArea.text = this.api.lang.getText("AREA") + " : " + sArea;
            if(this._vsZoom.value != 2)
            {
               this._mnMap.addSubareaClip(_loc4_,_loc7_ == -1 ? dofus.Constants.AREA_NO_ALIGNMENT_COLOR : _loc7_,20);
            }
            this._lblAreaName.text = _loc8_;
            this._lblArea._visible = true;
         }
         else
         {
            this.outMap();
         }
      }
   }
   function outMap(oEvent)
   {
      delete this._nOverSubareaID;
      if(!this.isDungeonMapDisplayed)
      {
         this._mnMap.removeAreaClip();
         if(this._lblAreaName.text != undefined)
         {
            this._lblAreaName.text = "";
         }
         this._lblArea._visible = false;
      }
   }
   function doubleClick(oEvent)
   {
      var _loc3_;
      var _loc4_;
      if(!this.api.datacenter.Game.isFight && !this.isDungeonMapDisplayed)
      {
         _loc3_ = oEvent.coordinates.x;
         _loc4_ = oEvent.coordinates.y;
         if(_loc3_ != undefined && _loc4_ != undefined)
         {
            this.api.network.Basics.autorisedMoveCommand(_loc3_,_loc4_);
         }
      }
   }
   function xtraLayerLoad(oEvent)
   {
      var _loc3_;
      switch(oEvent.mc._name)
      {
         case "dungeonHints":
            this.drawHintsDungeon();
            return;
         case "dungeonParchment":
            this.initDungeonParchment();
            return;
         default:
            _loc3_ = oEvent.mc._name;
            this.drawHintsOnCategoryLayer(Number(_loc3_.substr(5,_loc3_.length)));
            return;
      }
   }
   function xtraLayersLoaded(oEvent)
   {
      this.addToQueue({object:this,method:this.rebuildHintClusters});
   }
   function worldDataChanged(oEvent)
   {
      if(!this.isDungeonMapDisplayed && this["_mcFilter" + FILTER_CONQUEST_ID].selected)
      {
         this._mnMap.clear("hints" + FILTER_CONQUEST_ID);
         this.showHintsCategory(FILTER_CONQUEST_ID,true);
      }
   }
}
