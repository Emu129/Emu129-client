class ank.battlefield.MapHandler
{
   var _mcBattlefield;
   var _mcContainer;
   var _nAdjustTimer;
   var _nLastCellCount;
   var _nLoadRequest;
   var _oDatacenter;
   var _nTacticalBackgroundNum;
   var _bTacticalMode = false;
   static var OBJECT_TYPE_BACKGROUND = 1;
   static var OBJECT_TYPE_GROUND = 2;
   static var OBJECT_TYPE_OBJECT1 = 3;
   static var OBJECT_TYPE_OBJECT2 = 4;
   static var TIME_BEFORE_AJUSTING_MAP = 500;
   // Mode tactique de Dofus Retro (EMU129-127), dessiné par clips/gfx/tactic.swf. Un bloc de sol s'y appelle
   // 100<pente sur deux chiffres><1 ou 3>, le dernier chiffre alternant en damier.
   static var TACTICAL_GROUND_PREFIX = "100";
   static var TACTICAL_OBSTACLE_BASE = 100012;
   static var TACTICAL_OBSTACLE_TOP = 100010;
   static var TACTICAL_DECOR_COUNT = 3;
   static var MAP_CHANGE_OBJECT = 1030;
   static var CHALLENGE_OBJECT = 25;
   // Objets que le Retro laisse en place
   static var TACTICAL_KEPT_OBJECTS = [4561,4562];
   var _oLoadingCells = new Object();
   var _oSettingFrames = new Object();
   var _mclLoader = new MovieClipLoader();
   var _nMaxMapRender = 1;
   function MapHandler(b, c, d)
   {
      if(b != undefined)
      {
         this.initialize(b,c,d);
      }
      this._mclLoader.addListener(this);
   }
   function get LoaderRequestLeft()
   {
      return this._nLoadRequest;
   }
   function initialize(b, c, d)
   {
      this._mcBattlefield = b;
      this._oDatacenter = d;
      this._mcContainer = c;
   }
   function build(oMap, nCellNum, bBuildAll)
   {
      this._oDatacenter.Map = oMap;
      var _loc5_ = ank.battlefield.Constants.CELL_WIDTH;
      var _loc6_ = ank.battlefield.Constants.CELL_HALF_WIDTH;
      var _loc7_ = ank.battlefield.Constants.CELL_HALF_HEIGHT;
      var _loc8_ = ank.battlefield.Constants.LEVEL_HEIGHT;
      var _loc9_ = -1;
      var _loc10_ = 0;
      var _loc11_ = 0;
      var _loc12_ = oMap.data;
      var _loc13_ = _loc12_.length;
      var _loc14_ = oMap.width - 1;
      var _loc15_ = this._mcContainer.ExternalContainer;
      var _loc16_ = nCellNum != undefined;
      var _loc17_ = false;
      var _loc18_ = this._nLastCellCount == _loc13_;
      this._nLoadRequest = 0;
      if(!_loc16_ && (ank.battlefield.Constants.USE_STREAMING_FILES && ank.battlefield.Constants.STREAMING_METHOD == "explod"))
      {
         this._mcContainer.applyMask(false);
      }
      var _loc19_;
      if(oMap.backgroundNum != 0)
      {
         if(ank.battlefield.Constants.USE_STREAMING_FILES && (ank.battlefield.Constants.STREAMING_METHOD == "explod" && !_loc16_))
         {
            _loc19_ = _loc15_.Ground.createEmptyMovieClip("background",-1);
            _loc19_.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/BACKGROUND"];
            this._mclLoader.loadClip(ank.battlefield.Constants.STREAMING_GROUNDS_DIR + oMap.backgroundNum + ".swf",_loc19_);
            this._nLoadRequest++;
         }
         else if(ank.battlefield.Constants.STREAMING_METHOD != "")
         {
            _loc15_.Ground.attachMovie(oMap.backgroundNum,"background",-1).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/BACKGROUND"];
         }
         else
         {
            _loc15_.Ground.attach(oMap.backgroundNum,"background",-1).cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/BACKGROUND"];
         }
      }
      var _loc20_ = -1;
      var _loc21_;
      var _loc22_;
      var _loc23_;
      var _loc24_;
      var _loc26_;
      var _loc25_;
      var _loc28_;
      var _loc27_;
      var _loc29_;
      var _loc31_;
      var _loc30_;
      var _loc32_;
      var _loc33_;
      var _loc34_;
      while((_loc20_ = _loc20_ + 1) < _loc13_)
      {
         if(_loc9_ == _loc14_)
         {
            _loc9_ = 0;
            _loc10_ += 1;
            if(_loc11_ == 0)
            {
               _loc11_ = _loc6_;
               _loc14_ -= 1;
            }
            else
            {
               _loc11_ = 0;
               _loc14_ += 1;
            }
         }
         else
         {
            _loc9_ = _loc9_ + 1;
         }
         if(_loc16_)
         {
            if(_loc20_ < nCellNum)
            {
               continue;
            }
            if(_loc20_ > nCellNum)
            {
               return undefined;
            }
         }
         _loc21_ = _loc12_[_loc20_];
         if(_loc21_.active)
         {
            _loc22_ = _loc9_ * _loc5_ + _loc11_;
            _loc23_ = _loc10_ * _loc7_ - _loc8_ * (_loc21_.groundLevel - 7);
            _loc21_.x = _loc22_;
            _loc21_.y = _loc23_;
            if(_loc21_.movement || bBuildAll)
            {
               if(!_loc18_ && !_loc15_.InteractionCell["cell" + _loc20_])
               {
                  if(!_loc17_)
                  {
                     if(ank.battlefield.Constants.STREAMING_METHOD != "")
                     {
                        _loc24_ = _loc15_.InteractionCell.attachMovie("i" + _loc21_.groundSlope,"cell" + _loc20_,_loc20_,{_x:_loc22_,_y:_loc23_});
                     }
                     else
                     {
                        _loc24_ = _loc15_.InteractionCell.attachMovie("i" + _loc21_.groundSlope,"cell" + _loc20_,_loc20_,{_x:_loc22_,_y:_loc23_});
                     }
                  }
                  else
                  {
                     _loc24_ = _loc15_.InteractionCell.createEmptyMovieClip("cell" + _loc20_,_loc20_,{_x:_loc22_,_y:_loc23_});
                  }
                  _loc24_.__proto__ = ank.battlefield.mc.Cell.prototype;
                  _loc24_.initialize(this._mcBattlefield);
               }
               else
               {
                  _loc24_ = _loc15_.InteractionCell["cell" + _loc20_];
               }
               _loc21_.mc = _loc24_;
               _loc24_.data = _loc21_;
            }
            else
            {
               _loc15_.InteractionCell["cell" + _loc20_].removeMovieClip();
            }
            if(_loc21_.layerGroundNum != 0)
            {
               if(ank.battlefield.Constants.USE_STREAMING_FILES && ank.battlefield.Constants.STREAMING_METHOD == "explod")
               {
                  _loc26_ = true;
                  if(_loc16_)
                  {
                     _loc25_ = _loc15_.Ground["cell" + _loc20_];
                     if(_loc25_ != undefined && _loc25_.lastGroundID == _loc21_.layerGroundNum)
                     {
                        _loc25_.fullLoaded = _loc26_ = false;
                        this._oLoadingCells[_loc25_] = _loc21_;
                        this.onLoadInit(_loc25_);
                     }
                  }
                  if(_loc26_)
                  {
                     _loc25_ = _loc15_.Ground.createEmptyMovieClip("cell" + _loc20_,_loc20_);
                     _loc25_.fullLoaded = false;
                     this._oLoadingCells[_loc25_] = _loc21_;
                     this._mclLoader.loadClip(ank.battlefield.Constants.STREAMING_GROUNDS_DIR + _loc21_.layerGroundNum + ".swf",_loc25_);
                     this._nLoadRequest++;
                  }
               }
               else
               {
                  if(!_loc17_)
                  {
                     if(ank.battlefield.Constants.STREAMING_METHOD != "")
                     {
                        _loc25_ = _loc15_.Ground.attachMovie(_loc21_.layerGroundNum,"cell" + _loc20_,_loc20_);
                     }
                     else
                     {
                        _loc25_ = _loc15_.Ground.attach(_loc21_.layerGroundNum,"cell" + _loc20_,_loc20_);
                     }
                  }
                  else
                  {
                     _loc25_ = new MovieClip();
                  }
                  _loc25_.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/Ground"];
                  _loc25_._x = _loc22_;
                  _loc25_._y = _loc23_;
                  if(_loc21_.groundSlope != 1)
                  {
                     _loc25_.gotoAndStop(_loc21_.groundSlope);
                  }
                  else if(_loc21_.layerGroundRot != 0)
                  {
                     _loc25_._rotation = _loc21_.layerGroundRot * 90;
                     if(_loc25_._rotation % 180)
                     {
                        _loc25_._yscale = 192.86;
                        _loc25_._xscale = 51.85;
                     }
                  }
                  if(_loc21_.layerGroundFlip)
                  {
                     _loc25_._xscale *= -1;
                  }
               }
            }
            else
            {
               _loc15_.Ground["cell" + _loc20_].removeMovieClip();
            }
            if(_loc21_.layerObject1Num != 0)
            {
               if(ank.battlefield.Constants.USE_STREAMING_FILES && ank.battlefield.Constants.STREAMING_METHOD == "explod")
               {
                  _loc28_ = true;
                  if(_loc16_)
                  {
                     _loc27_ = _loc15_.Object1["cell" + _loc20_];
                     if(_loc27_ != undefined && _loc27_.lastObject1ID == _loc21_.layerObject1Num)
                     {
                        _loc27_.fullLoaded = _loc28_ = false;
                        this._oLoadingCells[_loc27_] = _loc21_;
                        this.onLoadInit(_loc27_);
                     }
                  }
                  if(_loc28_)
                  {
                     _loc27_ = _loc15_.Object1.createEmptyMovieClip("cell" + _loc20_,_loc20_);
                     _loc27_.fullLoaded = false;
                     this._oLoadingCells[_loc27_] = _loc21_;
                     this._mclLoader.loadClip(ank.battlefield.Constants.STREAMING_OBJECTS_DIR + _loc21_.layerObject1Num + ".swf",_loc27_);
                     this._nLoadRequest++;
                  }
               }
               else
               {
                  if(!_loc17_)
                  {
                     _loc27_ = _loc15_.Object1.attachMovie(_loc21_.layerObject1Num,"cell" + _loc20_,_loc20_);
                  }
                  else
                  {
                     _loc27_ = new MovieClip();
                  }
                  _loc27_.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/Object1"];
                  _loc27_._x = _loc22_;
                  _loc27_._y = _loc23_;
                  if(_loc21_.groundSlope == 1 && _loc21_.layerObject1Rot != 0)
                  {
                     _loc27_._rotation = _loc21_.layerObject1Rot * 90;
                     if(_loc27_._rotation % 180)
                     {
                        _loc27_._yscale = 192.86;
                        _loc27_._xscale = 51.85;
                     }
                  }
                  if(_loc21_.layerObject1Flip)
                  {
                     _loc27_._xscale *= -1;
                  }
               }
               _loc21_.mcObject1 = _loc27_;
            }
            else
            {
               _loc15_.Object1["cell" + _loc20_].removeMovieClip();
            }
            if(_loc21_.layerObjectExternal != "")
            {
               if(!_loc17_)
               {
                  _loc29_ = _loc15_.Object2.attachClassMovie(ank.battlefield.mc.InteractiveObject,"cellExt" + _loc20_,_loc20_ * 100 + 1);
               }
               _loc29_.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/ObjectExternal"];
               _loc29_.initialize(this._mcBattlefield,_loc21_,_loc21_.layerObjectExternalInteractive);
               _loc29_.loadExternalClip(_loc21_.layerObjectExternal,_loc21_.layerObjectExternalAutoSize);
               _loc29_._x = _loc22_;
               _loc29_._y = _loc23_;
               _loc21_.mcObjectExternal = _loc29_;
            }
            else
            {
               _loc15_.Object2["cellExt" + _loc20_].removeMovieClip();
               delete _loc21_.mcObjectExternal;
            }
            if(_loc21_.layerObject2Num != 0)
            {
               if(ank.battlefield.Constants.USE_STREAMING_FILES && ank.battlefield.Constants.STREAMING_METHOD == "explod")
               {
                  _loc31_ = true;
                  if(_loc16_)
                  {
                     _loc30_ = _loc15_.Object2["cell" + _loc20_];
                     if(_loc30_ != undefined && _loc30_.lastObject2ID == _loc21_.layerObject2Num)
                     {
                        _loc30_.fullLoaded = _loc31_ = false;
                        this._oLoadingCells[_loc30_] = _loc21_;
                        this.onLoadInit(_loc30_);
                     }
                  }
                  if(_loc31_)
                  {
                     _loc30_ = _loc15_.Object2.createEmptyMovieClip("cell" + _loc20_,_loc20_ * 100);
                     _loc30_.fullLoaded = false;
                     this._oLoadingCells[_loc30_] = _loc21_;
                     this._mclLoader.loadClip(ank.battlefield.Constants.STREAMING_OBJECTS_DIR + _loc21_.layerObject2Num + ".swf",_loc30_);
                     this._nLoadRequest++;
                  }
               }
               else
               {
                  if(!_loc17_)
                  {
                     _loc30_ = _loc15_.Object2.attachMovie(_loc21_.layerObject2Num,"cell" + _loc20_,_loc20_ * 100);
                  }
                  else
                  {
                     _loc30_ = new MovieClip();
                  }
                  _loc30_.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/Object2"];
                  if(_loc21_.layerObject2Interactive)
                  {
                     _loc30_.__proto__ = ank.battlefield.mc.InteractiveObject.prototype;
                     _loc30_.initialize(this._mcBattlefield,_loc21_,true);
                  }
                  _loc30_._x = _loc22_;
                  _loc30_._y = _loc23_;
                  if(_loc21_.layerObject2Flip)
                  {
                     _loc30_._xscale = -100;
                  }
               }
               _loc21_.mcObject2 = _loc30_;
            }
            else
            {
               _loc15_.Object2["cell" + _loc20_].removeMovieClip();
               delete _loc21_.mcObject2;
            }
         }
         else if(bBuildAll)
         {
            _loc32_ = _loc9_ * _loc5_ + _loc11_;
            _loc33_ = _loc10_ * _loc7_;
            _loc21_.x = _loc32_;
            _loc21_.y = _loc33_;
            _loc34_ = _loc15_.InteractionCell.attachMovie("i1","cell" + _loc20_,_loc20_,{_x:_loc32_,_y:_loc33_});
            _loc34_.__proto__ = ank.battlefield.mc.Cell.prototype;
            _loc34_.initialize(this._mcBattlefield);
            _loc21_.mc = _loc34_;
            _loc34_.data = _loc21_;
         }
      }
      if(!_loc16_)
      {
         if(ank.battlefield.Constants.USE_STREAMING_FILES && ank.battlefield.Constants.STREAMING_METHOD == "explod")
         {
            if(this._nAdjustTimer != undefined)
            {
               return undefined;
            }
            this._nAdjustTimer = _global.setInterval(this,"adjustAndMaskMap",TIME_BEFORE_AJUSTING_MAP);
         }
         else
         {
            this.adjustAndMaskMap();
         }
      }
   }
   function updateCell(nCellNum, oNewCell, sMaskHex, nPermanentLevel)
   {
      if(nCellNum > this.getCellCount())
      {
         ank.utils.Logger.err("[updateCell] Cellule " + nCellNum + " inexistante");
         return undefined;
      }
      if(nPermanentLevel == undefined || _global.isNaN(nPermanentLevel))
      {
         nPermanentLevel = 0;
      }
      else
      {
         nPermanentLevel = Number(nPermanentLevel);
      }
      var _loc6_ = _global.parseInt(sMaskHex,16);
      var _loc7_ = (_loc6_ & 0x010000) != 0;
      var _loc8_ = (_loc6_ & 0x8000) != 0;
      var _loc9_ = (_loc6_ & 0x4000) != 0;
      var _loc10_ = (_loc6_ & 0x2000) != 0;
      var _loc11_ = (_loc6_ & 0x1000) != 0;
      var _loc12_ = (_loc6_ & 0x0800) != 0;
      var _loc13_ = (_loc6_ & 0x0400) != 0;
      var _loc14_ = (_loc6_ & 0x0200) != 0;
      var _loc15_ = (_loc6_ & 0x0100) != 0;
      var _loc16_ = (_loc6_ & 0x80) != 0;
      var _loc17_ = (_loc6_ & 0x40) != 0;
      var _loc18_ = (_loc6_ & 0x20) != 0;
      var _loc19_ = (_loc6_ & 0x10) != 0;
      var _loc20_ = (_loc6_ & 8) != 0;
      var _loc21_ = (_loc6_ & 4) != 0;
      var _loc22_ = (_loc6_ & 2) != 0;
      var _loc23_ = (_loc6_ & 1) != 0;
      var _loc24_ = this._oDatacenter.Map.data[nCellNum];
      var _loc25_;
      if(nPermanentLevel > 0)
      {
         if(_loc24_.nPermanentLevel == 0)
         {
            _loc25_ = new ank.battlefield.datacenter.Cell();
            for(var k in _loc24_)
            {
               _loc25_[k] = _loc24_[k];
            }
            this._oDatacenter.Map.originalsCellsBackup.addItemAt(nCellNum,_loc25_);
            _loc24_.nPermanentLevel = nPermanentLevel;
         }
      }
      if(_loc10_)
      {
         _loc24_.active = oNewCell.active;
      }
      if(_loc11_)
      {
         _loc24_.lineOfSight = oNewCell.lineOfSight;
      }
      if(_loc12_)
      {
         _loc24_.movement = oNewCell.movement;
      }
      if(_loc13_)
      {
         _loc24_.groundLevel = oNewCell.groundLevel;
      }
      if(_loc14_)
      {
         _loc24_.groundSlope = oNewCell.groundSlope;
      }
      if(_loc15_)
      {
         _loc24_.layerGroundNum = oNewCell.layerGroundNum;
      }
      if(_loc16_)
      {
         _loc24_.layerGroundFlip = oNewCell.layerGroundFlip;
      }
      if(_loc17_)
      {
         _loc24_.layerGroundRot = oNewCell.layerGroundRot;
      }
      if(_loc18_)
      {
         _loc24_.layerObject1Num = oNewCell.layerObject1Num;
      }
      if(_loc20_)
      {
         _loc24_.layerObject1Rot = oNewCell.layerObject1Rot;
      }
      if(_loc19_)
      {
         _loc24_.layerObject1Flip = oNewCell.layerObject1Flip;
      }
      if(_loc22_)
      {
         _loc24_.layerObject2Flip = oNewCell.layerObject2Flip;
      }
      if(_loc23_)
      {
         _loc24_.layerObject2Interactive = oNewCell.layerObject2Interactive;
      }
      if(_loc21_)
      {
         _loc24_.layerObject2Num = oNewCell.layerObject2Num;
      }
      if(_loc9_)
      {
         _loc24_.layerObjectExternal = oNewCell.layerObjectExternal;
      }
      if(_loc8_)
      {
         _loc24_.layerObjectExternalInteractive = oNewCell.layerObjectExternalInteractive;
      }
      if(_loc7_)
      {
         _loc24_.layerObjectExternalAutoSize = oNewCell.layerObjectExternalAutoSize;
      }
      _loc24_.layerObjectExternalData = oNewCell.layerObjectExternalData;
      this.build(this._oDatacenter.Map,nCellNum);
   }
   function initializeMap(nPermanentLevel)
   {
      if(nPermanentLevel == undefined)
      {
         nPermanentLevel = Number.POSITIVE_INFINITY;
      }
      else
      {
         nPermanentLevel = Number(nPermanentLevel);
      }
      var _loc3_ = this._oDatacenter.Map;
      var _loc4_ = _loc3_.data;
      var _loc5_ = _loc3_.originalsCellsBackup.getItems();
      var _loc6_ = this._bTacticalMode;
      this._bTacticalMode = false;
      for(var k in _loc5_)
      {
         this.initializeCell(Number(k),nPermanentLevel);
      }
      if(_loc6_)
      {
         this.restoreBackground();
      }
   }
   function setTacticalMode(bActive)
   {
      // Mode tactique de Dofus Retro (EMU129-127) : le décor disparaît et chaque case devient un bloc en relief
      if(bActive == this._bTacticalMode)
      {
         return undefined;
      }
      var _loc3_ = this._oDatacenter.Map;
      this._bTacticalMode = bActive;
      if(bActive)
      {
         // build() redessine le fond à chaque case : il est retiré de la carte le temps du mode tactique
         this._nTacticalBackgroundNum = _loc3_.backgroundNum;
         _loc3_.backgroundNum = 0;
         // Les sols et le fond sont dans un clip de ground.swf : seul son clear() les efface
         this._mcContainer.ExternalContainer.Ground.clear();
         this.refreshTacticalMode();
         return undefined;
      }
      for(var k in _loc3_.data)
      {
         this.restoreTacticalCell(Number(k));
      }
      this.restoreBackground();
   }
   function refreshTacticalMode()
   {
      if(!this._bTacticalMode)
      {
         return undefined;
      }
      for(var k in this._oDatacenter.Map.data)
      {
         this.setTacticalCell(Number(k));
      }
      this.addTacticalDecor();
   }
   function restoreBackground()
   {
      this._oDatacenter.Map.backgroundNum = this._nTacticalBackgroundNum;
      // Le fond se dessine avec n'importe quelle case
      this.build(this._oDatacenter.Map,0);
   }
   function isTacticalCell(oCell)
   {
      if(!oCell.active)
      {
         return false;
      }
      for(var k in TACTICAL_KEPT_OBJECTS)
      {
         if(oCell.layerObject2Num == TACTICAL_KEPT_OBJECTS[k])
         {
            return false;
         }
      }
      return true;
   }
   function setTacticalCell(nCellNum)
   {
      var _loc3_ = this._oDatacenter.Map;
      var _loc4_ = _loc3_.data[nCellNum];
      if(!this.isTacticalCell(_loc4_))
      {
         return undefined;
      }
      var _loc5_;
      if(_loc4_.nPermanentLevel == 0)
      {
         _loc5_ = new ank.battlefield.datacenter.Cell();
         for(var k in _loc4_)
         {
            _loc5_[k] = _loc4_[k];
         }
         _loc3_.originalsCellsBackup.addItemAt(String(nCellNum),_loc5_);
         _loc4_.nPermanentLevel = 1;
      }
      _loc4_.layerGroundNum = 0;
      _loc4_.layerObject1Rot = 0;
      _loc4_.layerObject1Flip = false;
      _loc4_.layerObject2Flip = false;
      if(!_loc4_.lineOfSight)
      {
         _loc4_.layerObject1Num = TACTICAL_OBSTACLE_BASE;
      }
      else if(_loc4_.movement == 0 || _loc4_.movement == 1)
      {
         _loc4_.layerObject1Num = 0;
      }
      else
      {
         _loc4_.layerObject1Num = this.getTacticalGround(nCellNum,_loc4_.groundSlope);
      }
      if(_loc4_.layerObject2Num != CHALLENGE_OBJECT)
      {
         if(!_loc4_.lineOfSight)
         {
            _loc4_.layerObject2Num = TACTICAL_OBSTACLE_TOP;
         }
         else if(_loc4_.layerObject2Num != MAP_CHANGE_OBJECT)
         {
            _loc4_.layerObject2Num = 0;
         }
      }
      this.build(_loc3_,nCellNum);
   }
   function getTacticalGround(nCellNum, nSlope)
   {
      var _loc4_ = ank.battlefield.utils.Pathfinding.getCaseCoordonnee(this,nCellNum);
      var _loc5_ = Math.abs(_loc4_.x) % 2 == Math.abs(_loc4_.y) % 2;
      return Number(TACTICAL_GROUND_PREFIX + (nSlope > 9 ? "" : "0") + nSlope + (_loc5_ ? "1" : "3"));
   }
   function restoreTacticalCell(nCellNum)
   {
      var _loc3_ = this._oDatacenter.Map;
      var _loc4_ = _loc3_.data[nCellNum];
      var _loc5_ = _loc3_.originalsCellsBackup.getItemAt(String(nCellNum));
      if(_loc5_ == undefined || !this.isTacticalCell(_loc5_))
      {
         return undefined;
      }
      _loc4_.layerGroundNum = _loc5_.layerGroundNum;
      _loc4_.layerObject1Num = _loc5_.layerObject1Num;
      _loc4_.layerObject1Rot = _loc5_.layerObject1Rot;
      _loc4_.layerObject1Flip = _loc5_.layerObject1Flip;
      _loc4_.layerObject2Flip = _loc5_.layerObject2Flip;
      if(_loc4_.layerObject2Num != CHALLENGE_OBJECT)
      {
         _loc4_.layerObject2Num = _loc5_.layerObject2Num;
      }
      this.build(_loc3_,nCellNum);
   }
   function getTacticalSubarea()
   {
      // Couleurs (tc) et thème de décor (tt) de la zone, si l'option du mode tactique coloré est active
      var _loc2_ = _global.API;
      if(!_loc2_.kernel.OptionsManager.getOption("ColorfulTactic"))
      {
         return undefined;
      }
      return _loc2_.lang.getMapSubAreaText(_loc2_.datacenter.Map.subarea);
   }
   function applyTacticColor(mcPart, nColorIndex)
   {
      // Appelée par les blocs de tactic.swf pour chacune de leurs faces : garder ce nom
      var _loc4_ = this.getTacticalSubarea().tc[nColorIndex];
      if(_loc4_ != undefined)
      {
         new Color(mcPart).setRGB(_global.parseInt(_loc4_,16));
      }
   }
   function addTacticalDecor()
   {
      var _loc2_ = this.getTacticalSubarea().tt;
      if(_loc2_ == undefined)
      {
         return undefined;
      }
      var _loc3_ = this.getTacticalObstacles();
      var _loc4_ = Math.max(Math.floor(_loc3_.length / 9),3);
      var _loc5_ = 0;
      var _loc6_;
      while(_loc5_ * _loc4_ < _loc3_.length)
      {
         _loc6_ = _loc3_[_loc5_ * _loc4_].mcObject2;
         _loc6_.attachMovie(_loc2_,"Decor",_loc6_.getNextHighestDepth()).gotoAndStop(_loc5_ % TACTICAL_DECOR_COUNT + 1);
         _loc5_ = _loc5_ + 1;
      }
   }
   function getTacticalObstacles()
   {
      // Cases qui bloquent la vue, sans les premières lignes ni les bords de la carte
      var _loc2_ = this._oDatacenter.Map;
      var _loc3_ = 2 * _loc2_.width - 1;
      var _loc4_ = [];
      var _loc5_ = _loc2_.width * 3 + 1;
      while(_loc5_ < _loc2_.data.length)
      {
         if(!_loc2_.data[_loc5_].lineOfSight && (_loc5_ % _loc3_ != 0 && _loc5_ % _loc3_ != _loc2_.width - 1))
         {
            _loc4_.push(_loc2_.data[_loc5_]);
         }
         _loc5_ = _loc5_ + 1;
      }
      return _loc4_;
   }
   function initializeCell(nCellNum, nPermanentLevel)
   {
      if(nPermanentLevel == undefined)
      {
         nPermanentLevel = Number.POSITIVE_INFINITY;
      }
      else
      {
         nPermanentLevel = Number(nPermanentLevel);
      }
      var _loc4_ = this._oDatacenter.Map;
      var _loc5_ = _loc4_.data;
      var _loc6_ = _loc4_.originalsCellsBackup.getItemAt(String(nCellNum));
      if(_loc6_ == undefined)
      {
         ank.utils.Logger.err("La case est déjà dans son état init");
         return undefined;
      }
      if(_loc5_[nCellNum].nPermanentLevel <= nPermanentLevel)
      {
         // Qui se tient sur la cellule y reste : sans cela, le prochain sprite posé là prendrait sa profondeur et l'effacerait.
         _loc6_.allSpritesOn = _loc5_[nCellNum].allSpritesOn;
         _loc5_[nCellNum] = _loc6_;
         this.build(_loc4_,nCellNum);
         _loc4_.originalsCellsBackup.removeItemAt(String(nCellNum));
         if(this._bTacticalMode)
         {
            this.setTacticalCell(nCellNum);
         }
      }
   }
   function setObject2Frame(nCellNum, frame)
   {
      if(typeof frame == "number" && frame < 1)
      {
         ank.utils.Logger.err("[setObject2Frame] frame " + frame + " incorecte");
         return undefined;
      }
      if(nCellNum > this.getCellCount())
      {
         ank.utils.Logger.err("[setObject2Frame] Cellule " + nCellNum + " inexistante");
         return undefined;
      }
      var _loc4_ = this._oDatacenter.Map.data[nCellNum];
      var _loc5_ = _loc4_.mcObject2;
      if(ank.battlefield.Constants.USE_STREAMING_FILES && (ank.battlefield.Constants.STREAMING_METHOD == "explod" && !_loc5_.fullLoaded))
      {
         this._oSettingFrames[nCellNum] = frame;
      }
      else if(ank.battlefield.Constants.USE_STREAMING_FILES && ank.battlefield.Constants.STREAMING_METHOD == "explod")
      {
         for(var s in _loc5_)
         {
            if(_loc5_[s] instanceof MovieClip)
            {
               _loc5_[s].gotoAndStop(frame);
            }
         }
      }
      else
      {
         _loc5_.gotoAndStop(frame);
      }
   }
   function setObjectExternalFrame(nCellNum, frame)
   {
      if(typeof frame == "number" && frame < 1)
      {
         ank.utils.Logger.err("[setObject2Frame] frame " + frame + " incorecte");
         return undefined;
      }
      if(nCellNum > this.getCellCount())
      {
         ank.utils.Logger.err("[setObject2Frame] Cellule " + nCellNum + " inexistante");
         return undefined;
      }
      var _loc4_ = this._oDatacenter.Map.data[nCellNum];
      var _loc5_ = _loc4_.mcObjectExternal._mcExternal;
      _loc5_.gotoAndStop(frame);
   }
   function setObject2Interactive(nCellNum, bInteractive, nPermanentLevel)
   {
      if(nCellNum > this.getCellCount())
      {
         ank.utils.Logger.err("[setObject2State] Cellule " + nCellNum + " inexistante");
         return undefined;
      }
      var _loc5_ = this._oDatacenter.Map.data[nCellNum];
      _loc5_.mcObject2.select(false);
      var _loc6_ = new ank.battlefield.datacenter.Cell();
      _loc6_.layerObject2Interactive = bInteractive;
      this.updateCell(nCellNum,_loc6_,"1",nPermanentLevel);
   }
   function getCellCount(Void)
   {
      return this._oDatacenter.Map.data.length;
   }
   function getCellData(nCellNum)
   {
      return this._oDatacenter.Map.data[nCellNum];
   }
   function getCellsData(Void)
   {
      return this._oDatacenter.Map.data;
   }
   function getWidth(Void)
   {
      return this._oDatacenter.Map.width;
   }
   function getHeight(Void)
   {
      return this._oDatacenter.Map.height;
   }
   function getCaseNum(nX, nY)
   {
      var _loc4_ = this.getWidth();
      return nX * _loc4_ + nY * (_loc4_ - 1);
   }
   function getCellHeight(nCellNum)
   {
      var _loc3_ = this.getCellData(nCellNum);
      var _loc4_ = !(_loc3_.groundSlope == undefined || _loc3_.groundSlope == 1) ? 0.5 : 0;
      var _loc5_ = _loc3_.groundLevel != undefined ? _loc3_.groundLevel - 7 : 0;
      return _loc5_ + _loc4_;
   }
   function getLayerByCellPropertyName(oCellPropertyName)
   {
      var _loc3_ = new Array();
      for(var i in this._oDatacenter.Map.data)
      {
         _loc3_.push(this._oDatacenter.Map.data[i][oCellPropertyName]);
      }
      return _loc3_;
   }
   function resetEmptyCells()
   {
      var _loc2_ = this._mcBattlefield.spriteHandler.getSprites().getItems();
      var _loc3_ = new Array();
      for(var k in _loc2_)
      {
         _loc3_[_loc2_[k].cellNum] = true;
      }
      var _loc4_ = this.getCellCount();
      var _loc5_ = 0;
      var _loc6_ = 0;
      var _loc7_;
      while(_loc6_ < _loc4_)
      {
         if(_loc3_[_loc6_] != true)
         {
            _loc7_ = this._mcBattlefield.mapHandler.getCellData(_loc6_);
            _loc5_ += _loc7_.spriteOnCount;
            _loc7_.removeAllSpritesOnID();
         }
         _loc6_ = _loc6_ + 1;
      }
      if(_loc5_ > 0)
      {
      }
   }
   function adjustAndMaskMap()
   {
      if(this._nAdjustTimer != undefined)
      {
         _global.clearInterval(this._nAdjustTimer);
         this._nAdjustTimer = undefined;
      }
      this._mcContainer.applyMask(true);
      this._mcContainer.adjusteMap();
   }
   function onLoadInit(mc)
   {
      this._nLoadRequest--;
      if(this._oLoadingCells[mc] == undefined)
      {
         return undefined;
      }
      var _loc3_ = String(mc).split(".");
      var _loc4_ = _loc3_[_loc3_.length - 2];
      var _loc5_ = this._oLoadingCells[mc];
      var _loc0_;
      switch(_loc4_)
      {
         case "Ground":
            mc.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/Ground"];
            mc._x = Number(_loc5_.x);
            mc._y = Number(_loc5_.y);
            if(_loc5_.groundSlope == 1 && _loc5_.layerGroundRot != 0)
            {
               mc._rotation = _loc5_.layerGroundRot * 90;
               if(mc._rotation % 180)
               {
                  mc._yscale = 192.86;
                  mc._xscale = 51.85;
               }
               else
               {
                  var _temp_2 = mc;
                  mc._xscale = _loc0_ = 100;
                  _temp_2._yscale = _loc0_;
               }
            }
            else
            {
               mc._rotation = 0;
               var _temp_3 = mc;
               mc._xscale = _loc0_ = 100;
               _temp_3._yscale = _loc0_;
            }
            if(_loc5_.layerGroundFlip)
            {
               mc._xscale *= -1;
            }
            else
            {
               mc._xscale *= 1;
            }
            if(_loc5_.groundSlope != 1)
            {
               mc.gotoAndStop(_loc5_.groundSlope);
            }
            mc.lastGroundID = _loc5_.layerGroundNum;
            break;
         case "Object1":
            mc.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/Object1"];
            mc._x = Number(_loc5_.x);
            mc._y = Number(_loc5_.y);
            if(_loc5_.groundSlope == 1 && _loc5_.layerObject1Rot != 0)
            {
               mc._rotation = _loc5_.layerObject1Rot * 90;
               if(mc._rotation % 180)
               {
                  mc._yscale = 192.86;
                  mc._xscale = 51.85;
               }
               else
               {
                  var _temp_5 = mc;
                  mc._xscale = _loc0_ = 100;
                  _temp_5._yscale = _loc0_;
               }
            }
            else
            {
               mc._rotation = 0;
               var _temp_6 = mc;
               mc._xscale = _loc0_ = 100;
               _temp_6._yscale = _loc0_;
            }
            if(_loc5_.layerObject1Flip)
            {
               mc._xscale *= -1;
            }
            else
            {
               mc._xscale *= 1;
            }
            mc.lastObject1ID = _loc5_.layerObject1Num;
            break;
         case "Object2":
            mc.cacheAsBitmap = _global.CONFIG.cacheAsBitmap["mapHandler/Cell/Object2"];
            mc._x = Number(_loc5_.x);
            mc._y = Number(_loc5_.y);
            if(_loc5_.layerObject2Interactive)
            {
               mc.__proto__ = ank.battlefield.mc.InteractiveObject.prototype;
               mc.initialize(this._mcBattlefield,_loc5_,true);
            }
            else
            {
               mc.__proto__ = MovieClip.prototype;
            }
            if(_loc5_.layerObject2Flip)
            {
               mc._xscale = -100;
            }
            else
            {
               mc._xscale = 100;
            }
            mc.lastObject2ID = _loc5_.layerObject2Num;
      }
      var _loc6_;
      if(this._oSettingFrames[_loc5_.num] != undefined)
      {
         _loc6_ = this._oDatacenter.Map.data[_loc5_.num].mcObject2;
         for(var s in _loc6_)
         {
            if(_loc6_[s] instanceof MovieClip)
            {
               _loc6_[s].gotoAndStop(this._oSettingFrames[_loc5_.num]);
            }
         }
         delete this._oSettingFrames[_loc5_.num];
      }
      mc.fullLoaded = true;
      delete this._oLoadingCells[mc];
   }
}
