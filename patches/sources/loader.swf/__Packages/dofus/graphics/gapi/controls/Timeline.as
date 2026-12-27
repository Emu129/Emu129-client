class dofus.graphics.gapi.controls.Timeline extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aTs;
   var _vcChrono;
   var createEmptyMovieClip;
   var gapi;
   var layout_mc;
   static var CLASS_NAME = "Timeline";
   static var ITEM_WIDTH = 34;
   static var ITEM_SUMMONED_HEIGHT_DELTA = 2;
   static var ITEM_SUMMONED_WIDTH = 28;
   var _currentDisplayIndex = 0;
   var _itemsList = new Array();
   var _previousCharacList = new Array();
   var _depth = 0;
   var _bOpened = true;
   function Timeline()
   {
      super();
   }
   function set opened(bOpened)
   {
      this._bOpened = bOpened;
      this.layout_mc._visible = bOpened;
   }
   function get opened()
   {
      return this._bOpened;
   }
   function update()
   {
      this.generate();
   }
   function nextTurn(id, bWithoutTween)
   {
      if(bWithoutTween)
      {
         bWithoutTween = false;
      }
      var _loc4_ = this.layout_mc.items_mc["item" + id];
      if(_loc4_ == undefined)
      {
         return undefined;
      }
      this.layout_mc.pointer_mc._visible = true;
      this.stopChrono();
      this._vcChrono = _loc4_.chrono;
      if(bWithoutTween)
      {
         this.layout_mc.pointer_mc.move(_loc4_._x,0);
         this.layout_mc.pointer_mc._xscale = _loc4_._xscale;
         this.layout_mc.pointer_mc._yscale = _loc4_._yscale;
      }
      else
      {
         this.layout_mc.pointer_mc.moveTween(_loc4_._x,_loc4_._xscale);
      }
      this.layout_mc.pointer_mc._y = !_loc4_._oData.isSummoned ? 0 : ITEM_SUMMONED_HEIGHT_DELTA;
      this._currentDisplayIndex = id;
   }
   function hideItem(id)
   {
      this.setItemHidden(id,true);
   }
   function showItem(id)
   {
      this.setItemHidden(id,false);
   }
   function setItemHidden(id, bHidden)
   {
      // Un combattant vaincu quitte l'ordre de jeu, comme dans Dofus Retro (EMU129-137) ; le 1.29 le grisait
      this.layout_mc.items_mc["item" + id].isHidden = bHidden;
      this.generate();
   }
   function itemOver(id)
   {
      this.layout_mc.items_mc["item" + id].setHighlighted(true);
   }
   function itemOut(id)
   {
      this.layout_mc.items_mc["item" + id].setHighlighted(false);
   }
   function startChrono(nDuration)
   {
      this._vcChrono.startTimer(nDuration);
   }
   function stopChrono()
   {
      this._vcChrono.stopTimer();
   }
   function updateCharacters()
   {
      var _loc2_ = this.api.datacenter;
      var _loc3_ = new Array();
      var _loc4_ = 0;
      while(_loc4_ < this._aTs.length)
      {
         _loc3_.push(_loc2_.Sprites.getItemAt(this._aTs[_loc4_]));
         _loc4_ = _loc4_ + 1;
      }
      var _loc5_ = _loc3_.length;
      _loc4_ = 0;
      var _loc7_;
      var _loc6_;
      while(_loc4_ < _loc5_)
      {
         _loc7_ = _loc3_[_loc4_];
         _loc6_ = _loc7_.id;
         this.layout_mc.items_mc["item" + _loc6_].data = _loc7_;
         _loc4_ = _loc4_ + 1;
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.createEmptyMovieClip("layout_mc",10);
      this.layout_mc.createEmptyMovieClip("SummonedLayout",9);
      var _loc2_ = this.layout_mc.attachMovie("TimelinePointer","pointer_mc",10);
      _loc2_._visible = false;
      this.generate();
   }
   function generate(cs)
   {
      var _loc3_ = this.api.datacenter;
      if(cs == undefined)
      {
         cs = _loc3_.Game.turnSequence;
      }
      this._aTs = cs;
      var _loc4_ = new Array();
      var _loc5_ = 0;
      while(_loc5_ < cs.length)
      {
         if(_loc3_.Sprites.getItemAt(cs[_loc5_]) != undefined)
         {
            _loc4_.push(_loc3_.Sprites.getItemAt(cs[_loc5_]));
         }
         _loc5_ = _loc5_ + 1;
      }
      var _loc6_ = _loc4_.length;
      if(this.layout_mc.items_mc == undefined)
      {
         this.layout_mc.createEmptyMovieClip("items_mc",20);
      }
      var _loc7_ = 20;
      _loc5_ = 0;
      var _loc8_;
      while(_loc5_ < _loc6_)
      {
         _loc8_ = _loc4_[_loc5_];
         if(!this.layout_mc.items_mc["item" + _loc8_.id].isHidden)
         {
            _loc7_ += !_loc8_.isSummoned ? ITEM_WIDTH : ITEM_SUMMONED_WIDTH;
         }
         _loc5_ = _loc5_ + 1;
      }
      var _loc9_;
      var _loc10_;
      var _loc11_;
      for(var k in this._previousCharacList)
      {
         _loc9_ = this._previousCharacList[k].id;
         _loc10_ = false;
         for(var kk in _loc4_)
         {
            _loc11_ = _loc4_[kk].id;
            if(_loc9_ == _loc11_)
            {
               _loc10_ = true;
            }
         }
         if(!_loc10_)
         {
            this.layout_mc.items_mc["item" + _loc9_].removeMovieClip();
         }
      }
      var _loc13_ = - _loc7_;
      _loc5_ = 0;
      var _loc16_;
      var _loc12_;
      var _loc17_;
      var _loc14_;
      var _loc18_;
      var _loc15_;
      for(; _loc5_ < _loc6_; _loc5_ = _loc5_ + 1)
      {
         _loc16_ = _loc4_[_loc5_];
         _loc12_ = _loc16_.id;
         _loc17_ = this.layout_mc.items_mc["item" + _loc12_];
         if(_loc17_ == undefined)
         {
            _loc17_ = this.layout_mc.items_mc.attachMovie("TimelineItem","item" + _loc12_,this._depth++,{index:_loc5_,data:_loc16_,api:this.api,gapi:this.gapi});
         }
         _loc17_._visible = !_loc17_.isHidden;
         if(_loc17_.isHidden)
         {
            if(!_loc16_.isSummoned)
            {
               this.layout_mc.SummonedLayout["TISB" + _loc17_.index].removeMovieClip();
            }
            continue;
         }
         if(_loc16_.isSummoned)
         {
            _loc17_._xscale = 80;
            _loc17_._yscale = 80;
         }
         _loc17_._x = _loc13_;
         _loc17_._y = !_loc16_.isSummoned ? 0 : ITEM_SUMMONED_HEIGHT_DELTA;
         if(!_loc16_.isSummoned)
         {
            _loc14_ = _loc17_;
            this.layout_mc.SummonedLayout["TISB" + _loc17_.index].removeMovieClip();
         }
         else
         {
            _loc18_ = this.layout_mc.SummonedLayout["TISB" + _loc14_.index];
            if(_loc18_ == undefined)
            {
               _loc18_ = this.layout_mc.SummonedLayout.attachMovie("TimelineItemSummonedBg","TISB" + _loc14_.index,_loc14_.index);
            }
            _loc18_._x = _loc14_._x;
            _loc18_._mcBody._width = _loc17_._x - _loc14_._x + _loc17_._width + 1;
            _loc18_._mcEnd._x = _loc18_._mcBody._width;
         }
         _loc13_ += !_loc16_.isSummoned ? ITEM_WIDTH : ITEM_SUMMONED_WIDTH;
         _loc15_ = _loc17_;
      }
      if(this._currentDisplayIndex == 0)
      {
         // Le premier tour peut commencer avant que l'ordre de jeu soit affiché
         this._currentDisplayIndex = _loc3_.Game.currentPlayerID;
      }
      this.nextTurn(this._currentDisplayIndex,true);
      this._previousCharacList = _loc4_;
   }
}
