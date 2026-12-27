class ank.gapi.controls.MapNavigator extends ank.gapi.core.UIAdvancedComponent
{
   var __height;
   var __width;
   var _bTimerEnable;
   var _btnE;
   var _btnLocateClick;
   var _btnN;
   var _btnNE;
   var _btnNW;
   var _btnS;
   var _btnSE;
   var _btnSW;
   var _btnW;
   var _ldrMap;
   var _mcBorder;
   var _mcGrid;
   var _mcMap;
   var _mcMapBackground;
   var _mcMapBorder;
   var _mcMask;
   var _mcXtra;
   var _oLoadingLayers;
   var _nLastSubAreaID;
   var _nLayerCount;
   var _nMapHeight;
   var _nMapWidth;
   var _nXRefPress;
   var _nYRefPress;
   var _oLastCoordsOver;
   var _sLastMapEvent;
   var _sURL;
   var attachMovie;
   var createEmptyMovieClip;
   var dispatchEvent;
   var drawRoundRect;
   var gapi;
   var getStyle;
   var initialized;
   var mn;
   var setMovieClipColor;
   static var CLASS_NAME = "MapNavigator";
   // Ce que la tache dépasse de chaque case
   static var SPOT_MARGIN = 6;
   var _nButtonMargin = 5;
   var _bShowGrid = true;
   var _nZoom = 50;
   var _nWPage = 10;
   var _nHPage = 10;
   var _sInteractionMode = "move";
   var _nXCurrent = 0;
   var _nYCurrent = 0;
   function MapNavigator()
   {
      super();
   }
   function set buttonMargin(nButtonMargin)
   {
      this._nButtonMargin = Number(nButtonMargin);
   }
   function get buttonMargin()
   {
      return this._nButtonMargin;
   }
   function set showGrid(bShowGrid)
   {
      this._bShowGrid = bShowGrid;
      if(this.initialized)
      {
         this.drawGrid();
      }
   }
   function get showGrid()
   {
      return this._bShowGrid;
   }
   function set contentPath(sURL)
   {
      this._sURL = sURL;
      if(this.initialized)
      {
         this._ldrMap.contentPath = this._sURL;
      }
   }
   function get contentPath()
   {
      return this._sURL;
   }
   function set wPage(nXPage)
   {
      this._nWPage = nXPage;
   }
   function get wPage()
   {
      return this._nWPage;
   }
   function set hPage(nYPage)
   {
      this._nHPage = nYPage;
   }
   function get hPage()
   {
      return this._nHPage;
   }
   function set zoom(nZoom)
   {
      if(_global.isNaN(nZoom))
      {
         return;
      }
      if(nZoom > 100)
      {
         nZoom = 100;
      }
      if(nZoom < 10)
      {
         nZoom = 10;
      }
      this._nZoom = nZoom;
      if(this.initialized)
      {
         this.setZoom();
      }
   }
   function get zoom()
   {
      return this._nZoom;
   }
   function set interactionMode(sInteractionMode)
   {
      this._sInteractionMode = sInteractionMode;
      if(this.initialized)
      {
         this.applyInteractionMode();
      }
   }
   function get interactionMode()
   {
      return this._sInteractionMode;
   }
   function get virtualWPage()
   {
      return this._nWPage * this._nZoom / 100;
   }
   function get virtualHPage()
   {
      return this._nHPage * this._nZoom / 100;
   }
   function get currentX()
   {
      return this._nXCurrent;
   }
   function get currentY()
   {
      return this._nYCurrent;
   }
   function get loaderMap()
   {
      return this._ldrMap;
   }
   function setMapPosition(nX, nY)
   {
      this._mcXtra._yscale = this._nZoom;
      this._mcXtra._xscale = this._nZoom;
      if(nX == undefined || nY == undefined)
      {
         return undefined;
      }
      this.removeAreaClip();
      this._nXCurrent = nX;
      this._nYCurrent = nY;
      var _loc4_ = this._ldrMap.content;
      this._mcXtra._x = (- this.virtualWPage) * (0.5 + nX);
      _loc4_._x = this._mcXtra._x;
      this._mcXtra._y = (- this.virtualHPage) * (0.5 + nY);
      _loc4_._y = this._mcXtra._y;
      var _loc5_ = 15;
      var _loc6_ = 15;
      var _loc7_ = Math.floor(nX - this._nMapWidth / (2 * this.virtualWPage) + 0.5);
      var _loc8_ = Math.floor(nY - this._nMapHeight / (2 * this.virtualHPage) + 0.5);
      var _loc9_ = Math.floor(_loc7_ / _loc5_);
      var _loc10_ = Math.floor(_loc8_ / _loc6_);
      var _loc11_ = _loc9_ + Math.ceil(Math.floor(this._nMapWidth / this.virtualWPage) / _loc5_);
      var _loc12_ = _loc10_ + Math.ceil(Math.floor(this._nMapHeight / this.virtualHPage) / _loc6_);
      for(var k in this._ldrMap.content)
      {
         this._ldrMap.content[k].removeMovieClip();
      }
      var _loc13_ = _loc9_;
      var _loc14_;
      while(_loc13_ <= _loc11_)
      {
         _loc14_ = _loc10_;
         while(_loc14_ <= _loc12_)
         {
            this._ldrMap.content.attachMovie(_loc13_ + "_" + _loc14_,_loc13_ + "_" + _loc14_,this._ldrMap.content.getNextHighestDepth(),{_yscale:this._nZoom,_xscale:this._nZoom,_x:_loc13_ * _loc5_ * this.virtualWPage,_y:_loc14_ * _loc6_ * this.virtualHPage});
            _loc14_ = _loc14_ + 1;
         }
         _loc13_ = _loc13_ + 1;
      }
   }
   function addSubareaClip(nSubAreaID, nColor, nAlpha)
   {
      if(nSubAreaID == this._nLastSubAreaID)
      {
         return undefined;
      }
      this.removeAreaClip();
      this.addMapsClip(this.api.kernel.AreasManager.getMapsOfSubArea(nSubAreaID),"_mcSubarea",nColor,nAlpha);
      this._nLastSubAreaID = nSubAreaID;
   }
   // Une tache de couleur sur ces cases. Elle passe par une image pour que les cases qui se chevauchent ne se foncent pas.
   function addMapsClip(aMaps, sName, nColor, nAlpha)
   {
      if(this._ldrMap.content == undefined || aMaps.length == 0)
      {
         return undefined;
      }
      var nMargin = SPOT_MARGIN * this._nZoom / 100;
      var nXMin = aMaps[0].x;
      var nXMax = nXMin;
      var nYMin = aMaps[0].y;
      var nYMax = nYMin;
      var i = 1;
      while(i < aMaps.length)
      {
         nXMin = Math.min(nXMin,aMaps[i].x);
         nXMax = Math.max(nXMax,aMaps[i].x);
         nYMin = Math.min(nYMin,aMaps[i].y);
         nYMax = Math.max(nYMax,aMaps[i].y);
         i = i + 1;
      }
      var mcDraw = this.createEmptyMovieClip("_mcSpotDraw",this.getNextHighestDepth());
      i = 0;
      while(i < aMaps.length)
      {
         this.drawRoundRect(mcDraw,(aMaps[i].x - nXMin) * this.virtualWPage,(aMaps[i].y - nYMin) * this.virtualHPage,this.virtualWPage + 2 * nMargin,this.virtualHPage + 2 * nMargin,nMargin,nColor,100);
         i = i + 1;
      }
      var bmpSpot = new flash.display.BitmapData(Math.ceil((nXMax - nXMin + 1) * this.virtualWPage + 2 * nMargin),Math.ceil((nYMax - nYMin + 1) * this.virtualHPage + 2 * nMargin),true,0);
      bmpSpot.draw(mcDraw);
      mcDraw.removeMovieClip();
      var mcSpot = this._ldrMap.content.createEmptyMovieClip(sName,this._ldrMap.content.getNextHighestDepth());
      mcSpot.attachBitmap(bmpSpot,0,"auto",true);
      mcSpot._x = nXMin * this.virtualWPage - nMargin;
      mcSpot._y = nYMin * this.virtualHPage - nMargin;
      mcSpot._alpha = nAlpha;
   }
   // Un calque de couleur sur ces cases, qui suit la carte quand on la déplace ou qu'on la grossit (EMU129-147)
   function highlightMaps(sLayer, aMaps, nColor, nAlpha)
   {
      var mcLayer = this.createXtraLayer(sLayer);
      mcLayer._alpha = nAlpha;
      mcLayer.beginFill(nColor);
      var i = 0;
      while(i < aMaps.length)
      {
         var nX = aMaps[i].x * this._nWPage;
         var nY = aMaps[i].y * this._nHPage;
         mcLayer.moveTo(nX,nY);
         mcLayer.lineTo(nX + this._nWPage,nY);
         mcLayer.lineTo(nX + this._nWPage,nY + this._nHPage);
         mcLayer.lineTo(nX,nY + this._nHPage);
         mcLayer.lineTo(nX,nY);
         i = i + 1;
      }
      mcLayer.endFill();
   }
   function removeAreaClip()
   {
      this._ldrMap.content._mcSubarea.removeMovieClip();
      delete this._nLastSubAreaID;
   }
   function addXtraClip(sLink, sLayer, nX, nY, nColor, nAlpha, bDispatchClickEvent, bDontAddIfXtra)
   {
      var _loc10_ = this._mcXtra[sLayer]["clipByCoord_" + nX + "_" + nY];
      if(bDontAddIfXtra == true && _loc10_ != undefined)
      {
         return _loc10_;
      }
      var _loc11_ = this._nWPage * (0.5 + nX);
      var _loc12_ = this._nHPage * (0.5 + nY);
      var _loc14_ = this.createXtraLayer(sLayer);
      var _loc13_ = _loc14_.getNextHighestDepth();
      var _loc15_ = _loc14_.attachMovie(sLink,"clip" + _loc13_,_loc13_,{_x:_loc11_,_y:_loc12_});
      this._mcXtra[sLayer]["clipByCoord_" + nX + "_" + nY] = _loc15_;
      var _loc16_;
      if(nColor != undefined)
      {
         _loc16_ = new Color(_loc15_._mcColor);
         _loc16_.setRGB(nColor);
      }
      if(bDispatchClickEvent)
      {
         _loc15_.mn = this;
         _loc15_.onRelease = function()
         {
            this.mn.click({target:this.mn._btnLocateClick});
         };
      }
      _loc15_._alpha = nAlpha != undefined ? nAlpha : 100;
      return _loc15_;
   }
   // Un clip vide au centre d'une case
   function createXtraClip(sLayer, nX, nY)
   {
      var mcLayer = this.createXtraLayer(sLayer);
      var nDepth = mcLayer.getNextHighestDepth();
      var mcClip = mcLayer.createEmptyMovieClip("clip" + nDepth,nDepth);
      mcClip._x = this._nWPage * (0.5 + nX);
      mcClip._y = this._nHPage * (0.5 + nY);
      mcClip.mn = this;
      mcClip.onRelease = function()
      {
         this.mn.click({target:this.mn._btnLocateClick});
      };
      return mcClip;
   }
   // Les calques posés par-dessus les autres, quel que soit leur ordre d'arrivée
   function getLayerBaseDepth(sLayer)
   {
      switch(sLayer)
      {
         case "hintClusters":
            return 10000;
         case "highlight":
            return 20000;
         case "flag":
            return 30000;
         default:
            return 0;
      }
   }
   function loadXtraLayer(sFile, sLayer)
   {
      this._oLoadingLayers[sLayer] = true;
      var _loc4_ = this.createXtraLayer(sLayer);
      var _loc5_ = new MovieClipLoader();
      _loc5_.addListener(this);
      _loc5_.loadClip(sFile,_loc4_);
   }
   function createXtraLayer(sLayer)
   {
      var _loc4_ = this._mcXtra[sLayer];
      if(_loc4_ == undefined)
      {
         this._nLayerCount = this._nLayerCount + 1;
         _loc4_ = this._mcXtra.createEmptyMovieClip(sLayer,this.getLayerBaseDepth(sLayer) + this._nLayerCount);
      }
      return _loc4_;
   }
   function getXtraLayer(sLayer)
   {
      return this._mcXtra[sLayer];
   }
   function clear(sLayer)
   {
      if(sLayer != undefined)
      {
         this._mcXtra[sLayer].removeMovieClip();
         delete this._oLoadingLayers[sLayer];
      }
      else
      {
         for(var k in this._mcXtra)
         {
            this._mcXtra[k].removeMovieClip();
         }
         this._oLoadingLayers = {};
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this._oLoadingLayers = {};
      this._nLayerCount = 0;
   }
   function createChildren()
   {
      var _loc2_ = {styleName:"none",backgroundDown:"ButtonSimpleRectangleUpDown",backgroundUp:"ButtonSimpleRectangleUpDown"};
      this.attachMovie("Rectangle","_mcBorder",0);
      this.attachMovie("Button","_btnNW",10,_loc2_);
      this.attachMovie("Button","_btnN",20,_loc2_);
      this.attachMovie("Button","_btnNE",30,_loc2_);
      this.attachMovie("Button","_btnW",40,_loc2_);
      this.attachMovie("Button","_btnE",50,_loc2_);
      this.attachMovie("Button","_btnSW",60,_loc2_);
      this.attachMovie("Button","_btnS",70,_loc2_);
      this.attachMovie("Button","_btnSE",80,_loc2_);
      this.attachMovie("Button","_btnLocateClick",90,_loc2_);
      this.attachMovie("Rectangle","_mcMapBorder",100);
      this.attachMovie("Rectangle","_mcMapBackground",110);
      this.createEmptyMovieClip("_mcMap",120);
      this._ldrMap = ank.gapi.controls.Loader(this._mcMap.attachMovie("Loader","_ldrMap",10,{centerContent:false,scaleContent:false,autoLoad:true,contentPath:this._sURL}));
      this.attachMovie("Rectangle","_mcMask",130);
      this._mcMap.setMask(this._mcMask);
      this._mcMap.createEmptyMovieClip("_mcGrid",140);
      this._mcGrid = this._mcMap._mcGrid;
      this._mcMap.createEmptyMovieClip("_mcXtra",200);
      this._mcXtra = this._mcMap._mcXtra;
      this._ldrMap.addEventListener("initialization",this);
      this._btnNW.addEventListener("click",this);
      this._btnN.addEventListener("click",this);
      this._btnNE.addEventListener("click",this);
      this._btnW.addEventListener("click",this);
      this._btnE.addEventListener("click",this);
      this._btnSW.addEventListener("click",this);
      this._btnS.addEventListener("click",this);
      this._btnSE.addEventListener("click",this);
      this._btnLocateClick.addEventListener("click",this);
      this._btnNW.addEventListener("over",this);
      this._btnN.addEventListener("over",this);
      this._btnNE.addEventListener("over",this);
      this._btnW.addEventListener("over",this);
      this._btnE.addEventListener("over",this);
      this._btnSW.addEventListener("over",this);
      this._btnS.addEventListener("over",this);
      this._btnSE.addEventListener("over",this);
      this._btnNW.addEventListener("out",this);
      this._btnN.addEventListener("out",this);
      this._btnNE.addEventListener("out",this);
      this._btnW.addEventListener("out",this);
      this._btnE.addEventListener("out",this);
      this._btnSW.addEventListener("out",this);
      this._btnS.addEventListener("out",this);
      this._btnSE.addEventListener("out",this);
      this.applyInteractionMode();
   }
   function arrange()
   {
      var _loc2_ = this.__width - 2;
      var _loc3_ = this.__height - 2;
      var _loc4_ = _loc2_ / 3;
      var _loc5_ = _loc3_ / 3;
      var _loc6_ = _loc2_ - this._nButtonMargin * 2 - 2;
      var _loc7_ = _loc3_ - this._nButtonMargin * 2 - 2;
      this._mcBorder._width = this.__width;
      this._mcBorder._height = this.__height;
      this._btnNW.setSize(_loc4_,_loc5_);
      this._btnN.setSize(_loc4_ - 2,_loc5_);
      this._btnNE.setSize(_loc4_,_loc5_);
      this._btnW.setSize(_loc4_,_loc5_ - 2);
      this._btnE.setSize(_loc4_,_loc5_ - 2);
      this._btnSW.setSize(_loc4_,_loc5_);
      this._btnS.setSize(_loc4_ - 2,_loc5_);
      this._btnSE.setSize(_loc4_,_loc5_);
      this._btnSW._x = 1;
      this._btnW._x = 1;
      this._btnNW._x = 1;
      this._btnS._x = _loc4_ + 2;
      this._btnN._x = this._btnS._x;
      this._btnSE._x = _loc4_ * 2 + 1;
      this._btnE._x = this._btnSE._x;
      this._btnNE._x = this._btnSE._x;
      this._btnNE._y = 1;
      this._btnN._y = 1;
      this._btnNW._y = 1;
      this._btnE._y = _loc5_ + 2;
      this._btnW._y = this._btnE._y;
      this._btnSE._y = _loc5_ * 2 + 1;
      this._btnS._y = this._btnSE._y;
      this._btnSW._y = this._btnSE._y;
      this._mcMapBorder._width = _loc6_ + 2;
      this._mcMapBorder._height = _loc7_ + 2;
      this._mcMapBorder._y = this._nButtonMargin + 1;
      this._mcMapBorder._x = this._mcMapBorder._y;
      this._mcMapBackground._width = _loc6_;
      this._mcMask._width = _loc6_;
      this._mcMapBackground._height = _loc7_;
      this._mcMask._height = _loc7_;
      this._mcMapBackground._y = this._nButtonMargin + 2;
      this._mcMapBackground._x = this._mcMapBackground._y;
      this._mcMask._y = this._mcMapBackground._y;
      this._mcMask._x = this._mcMapBackground._y;
      this._btnLocateClick._y = this._mcMapBackground._y;
      this._btnLocateClick._x = this._mcMapBackground._y;
      this._mcMap._x = this.__width / 2;
      this._mcMap._y = this.__height / 2;
      this._mcGrid._x = (- this.__width) / 2 + this._nButtonMargin + 2;
      this._mcGrid._y = (- this.__height) / 2 + this._nButtonMargin + 2;
      this._btnLocateClick.setSize(_loc6_,_loc7_);
      this._nMapWidth = this.__width - this._nButtonMargin * 2 - 4;
      this._nMapHeight = this.__height - this._nButtonMargin * 2 - 4;
      this.setZoom();
      this.setMapPosition(0,0);
   }
   function draw()
   {
      var _loc2_ = this.getStyle();
      this.addToQueue({object:this,method:this.drawButtons});
      this.setMovieClipColor(this._mcBorder,_loc2_.bordercolor);
      this.setMovieClipColor(this._mcMapBorder,_loc2_.bordercolor);
      this.setMovieClipColor(this._mcGrid,_loc2_.gridcolor);
      this.setMovieClipColor(this._mcMapBackground,_loc2_.bgcolor);
   }
   // À l'image suivante : donné trop tôt, le style n'atteint pas toujours le fond des boutons, qui restent magenta
   function drawButtons()
   {
      var aButtons = [this._btnNW,this._btnN,this._btnNE,this._btnW,this._btnE,this._btnSW,this._btnS,this._btnSE];
      var i = 0;
      while(i < aButtons.length)
      {
         aButtons[i].styleName = this.getStyle().buttonstyle;
         i = i + 1;
      }
   }
   function drawGrid(bZoomAccept)
   {
      if(bZoomAccept == undefined)
      {
         bZoomAccept = true;
      }
      this._mcGrid.clear();
      var _loc3_;
      var _loc4_;
      if(this._bShowGrid && bZoomAccept)
      {
         _loc3_ = (this._nMapWidth - this.virtualWPage) / 2;
         while(_loc3_ > 0)
         {
            this.drawRoundRect(this._mcGrid,_loc3_,0,1,this._nMapHeight,0,0);
            _loc3_ -= this.virtualWPage;
         }
         _loc3_ = (this._nMapWidth + this.virtualWPage) / 2;
         while(_loc3_ < this._nMapWidth)
         {
            this.drawRoundRect(this._mcGrid,_loc3_,0,1,this._nMapHeight,0,0);
            _loc3_ += this.virtualWPage;
         }
         _loc4_ = (this._nMapHeight - this.virtualHPage) / 2;
         while(_loc4_ > 0)
         {
            this.drawRoundRect(this._mcGrid,0,_loc4_,this._nMapWidth,1,0,0);
            _loc4_ -= this.virtualHPage;
         }
         _loc4_ = (this._nMapHeight + this.virtualHPage) / 2;
         while(_loc4_ < this._nMapHeight)
         {
            this.drawRoundRect(this._mcGrid,0,_loc4_,this._nMapWidth,1,0,0);
            _loc4_ += this.virtualHPage;
         }
      }
   }
   function setZoom()
   {
      this.setMapPosition(this._nXCurrent,this._nYCurrent);
      this.drawGrid(true);
      this.dispatchEvent({type:"zoom"});
   }
   function moveMap(nXWay, nYWay)
   {
      this.setMapPosition(this._nXCurrent + nXWay,this._nYCurrent + nYWay);
   }
   function applyInteractionMode()
   {
      delete this._oLastCoordsOver;
      switch(this._sInteractionMode)
      {
         case "move":
            this._btnNW.enabled = true;
            this._btnN.enabled = true;
            this._btnNE.enabled = true;
            this._btnW.enabled = true;
            this._btnE.enabled = true;
            this._btnSW.enabled = true;
            this._btnS.enabled = true;
            this._btnSE.enabled = true;
            break;
         case "zoom+":
         case "zoom-":
         case "select":
            this._btnNW.enabled = false;
            this._btnN.enabled = false;
            this._btnNE.enabled = false;
            this._btnW.enabled = false;
            this._btnE.enabled = false;
            this._btnSW.enabled = false;
            this._btnS.enabled = false;
            this._btnSE.enabled = false;
         default:
            return;
      }
   }
   function getRealFromCoordinates(nX, nY)
   {
      var _loc4_ = this.virtualWPage * (nX - this._nXCurrent - 0.5);
      var _loc5_ = this.virtualHPage * (nY - this._nYCurrent - 0.5);
      return {x:_loc4_,y:_loc5_};
   }
   function getCoordinatesFromReal(nRealX, nRealY)
   {
      var _loc4_ = Math.floor((nRealX + this.virtualWPage * 0.5) / this.virtualWPage) + this._nXCurrent;
      var _loc5_ = Math.floor((nRealY + this.virtualHPage * 0.5) / this.virtualHPage) + this._nYCurrent;
      return {x:_loc4_,y:_loc5_};
   }
   function getCoordinatesFromRealWithRef(nRealX, nRealY)
   {
      var _loc4_ = Math.floor((nRealX + this.virtualWPage * 0.5) / this.virtualWPage) - this._nXRefPress;
      var _loc5_ = Math.floor((nRealY + this.virtualHPage * 0.5) / this.virtualHPage) - this._nYRefPress;
      return {x:_loc4_,y:_loc5_};
   }
   function onMouseDown()
   {
      var _loc2_;
      if(this._sInteractionMode == "move")
      {
         if(this._mcMapBackground.hitTest(_root._xmouse,_root._ymouse,true))
         {
            delete this._oLastCoordsOver;
            _loc2_ = this.getCoordinatesFromReal(this._ldrMap._xmouse,this._ldrMap._ymouse);
            this._nXRefPress = _loc2_.x;
            this._nYRefPress = _loc2_.y;
            this.gapi.hideTooltip();
            this.gapi.setCursor({iconFile:"MapNavigatorMoveCursor"});
         }
      }
   }
   function onMouseUp()
   {
      delete this._nXRefPress;
      delete this._nYRefPress;
      this.gapi.removeCursor();
      var _loc2_;
      var _loc3_;
      var _loc4_;
      if(this._mcMapBackground.hitTest(_root._xmouse,_root._ymouse,true))
      {
         if(this._bTimerEnable != true)
         {
            this._bTimerEnable = true;
            ank.utils.Timer.setTimer(this,"mapnavigator",this,this.onClickTimer,ank.gapi.Gapi.DBLCLICK_DELAY);
         }
         else
         {
            this.onClickTimer();
            _loc2_ = this._ldrMap._xmouse;
            _loc3_ = this._ldrMap._ymouse;
            _loc4_ = this.getCoordinatesFromReal(_loc2_,_loc3_);
            this.dispatchEvent({type:"doubleClick",coordinates:_loc4_});
         }
      }
   }
   function onMouseMove()
   {
      var _loc2_;
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      if(this._mcMapBackground.hitTest(_root._xmouse,_root._ymouse,true))
      {
         _loc2_ = this._ldrMap._xmouse;
         _loc3_ = this._ldrMap._ymouse;
         if(this._nXRefPress == undefined)
         {
            _loc4_ = this.getCoordinatesFromReal(_loc2_,_loc3_);
            if(this._oLastCoordsOver.x != _loc4_.x || this._oLastCoordsOver.y != _loc4_.y)
            {
               _loc5_ = this.getRealFromCoordinates(_loc4_.x,_loc4_.y);
               this._ldrMap.localToGlobal(_loc5_);
               this.gapi.showTooltip("[" + _loc4_.x + ", " + _loc4_.y + "]",_loc5_.x,_loc5_.y - 20);
               this.dispatchEvent({type:"overMap",coordinates:_loc4_});
               this._sLastMapEvent = "overMap";
               this._oLastCoordsOver = _loc4_;
            }
         }
         else
         {
            _loc6_ = this.getCoordinatesFromRealWithRef(_loc2_,_loc3_);
            this.setMapPosition(- _loc6_.x,- _loc6_.y);
         }
      }
      else if(this._sLastMapEvent != "outMap")
      {
         this.dispatchEvent({type:"outMap"});
         this._sLastMapEvent = "outMap";
         this.gapi.hideTooltip();
      }
   }
   function click(oEvent)
   {
      var _loc3_;
      var _loc4_;
      var _loc5_;
      switch(oEvent.target._name)
      {
         case "_btnNW":
            this.moveMap(-1,-1);
            break;
         case "_btnN":
            this.moveMap(0,-1);
            break;
         case "_btnNE":
            this.moveMap(1,-1);
            break;
         case "_btnW":
            this.moveMap(-1,0);
            break;
         case "_btnE":
            this.moveMap(1,0);
            break;
         case "_btnSW":
            this.moveMap(-1,1);
            break;
         case "_btnS":
            this.moveMap(0,1);
            break;
         case "_btnSE":
            this.moveMap(1,1);
            break;
         case "_btnLocateClick":
            _loc3_ = this._ldrMap._xmouse;
            _loc4_ = this._ldrMap._ymouse;
            _loc5_ = this.getCoordinatesFromReal(_loc3_,_loc4_);
            switch(this._sInteractionMode)
            {
               case "zoom+":
               case "zoom-":
                  this.zoom = this._nZoom + (this._sInteractionMode != "zoom+" ? -5 : 5);
                  break;
               case "select":
                  this.dispatchEvent({type:"select",coordinates:_loc5_});
            }
      }
      this.gapi.hideTooltip();
   }
   function over(oEvent)
   {
      this.dispatchEvent(oEvent);
   }
   function out(oEvent)
   {
      this.dispatchEvent(oEvent);
   }
   function initialization(oEvent)
   {
      this.setZoom();
   }
   function onLoadInit(m)
   {
      this.dispatchEvent({type:"xtraLayerLoad",mc:m});
      this.onLayerLoaded(m._name);
   }
   function onLoadError(m)
   {
      this.onLayerLoaded(m._name);
   }
   function onLayerLoaded(sLayer)
   {
      delete this._oLoadingLayers[sLayer];
      for(var sLoading in this._oLoadingLayers)
      {
         return undefined;
      }
      this.dispatchEvent({type:"xtraLayersLoaded"});
   }
   function onClickTimer()
   {
      ank.utils.Timer.removeTimer(this,"mapnavigator");
      this._bTimerEnable = false;
   }
}
