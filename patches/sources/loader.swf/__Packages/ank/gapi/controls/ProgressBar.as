class ank.gapi.controls.ProgressBar extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _mcRenderer;
   var _mcRendererUber;
   var addToQueue;
   var attachMovie;
   var dispatchEvent;
   var onRollOut;
   var onRollOver;
   static var CLASS_NAME = "ProgressBar";
   var _sRenderer = "ProgressBarDefaultRenderer";
   var _nValue = 0;
   var _nMinimum = 0;
   var _nMaximum = 100;
   // Seconde valeur, dessinée par-dessus la première (part d'avant le gain), comme dans Dofus Retro (EMU129-138)
   var _nUberValue;
   var _bDisableBackground = false;
   function ProgressBar()
   {
      super();
   }
   function set renderer(sRenderer)
   {
      if(this._bInitialized)
      {
         return;
      }
      this._sRenderer = sRenderer;
   }
   function set minimum(nMinimum)
   {
      this._nMinimum = Number(nMinimum);
   }
   function get minimum()
   {
      return this._nMinimum;
   }
   function set maximum(nMaximum)
   {
      this._nMaximum = Number(nMaximum);
   }
   function get maximum()
   {
      return this._nMaximum;
   }
   function set value(nValue)
   {
      if(nValue > this._nMaximum)
      {
         nValue = this._nMaximum;
      }
      if(nValue < this._nMinimum)
      {
         nValue = this._nMinimum;
      }
      this._nValue = Number(nValue);
      this.addToQueue({object:this,method:this.applyValue});
   }
   function get value()
   {
      return this._nValue;
   }
   function set uberValue(nValue)
   {
      this._nUberValue = Math.max(this._nMinimum,Math.min(this._nMaximum,Number(nValue)));
      this.addToQueue({object:this,method:this.applyUberValue});
   }
   function get uberValue()
   {
      return this._nUberValue;
   }
   function set disableBackground(bDisable)
   {
      this._bDisableBackground = bDisable;
   }
   function get disableBackground()
   {
      return this._bDisableBackground;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.attachMovie(this._sRenderer,"_mcRenderer",10);
      this.hideUp(true);
      if(this._bDisableBackground)
      {
         this.hideBackground(this._mcRenderer);
      }
   }
   function size()
   {
      super.size();
   }
   function arrange()
   {
      this._mcRenderer._mcBgLeft._height = this._mcRenderer._mcBgMiddle._height = this._mcRenderer._mcBgRight._height = this.__height;
      var _loc2_ = this._mcRenderer._mcBgLeft._yscale;
      this._mcRenderer._mcBgLeft._xscale = this._mcRenderer._mcUpLeft._xscale = this._mcRenderer._mcUpLeft._yscale = _loc2_;
      this._mcRenderer._mcBgRight._xscale = this._mcRenderer._mcUpRight._xscale = this._mcRenderer._mcUpRight._yscale = _loc2_;
      this._mcRenderer._mcUpMiddle._yscale = _loc2_;
      var _loc3_ = this._mcRenderer._mcBgLeft._width;
      var _loc4_ = this._mcRenderer._mcBgLeft._width;
      this._mcRenderer._mcBgLeft._x = this._mcRenderer._mcBgLeft._y = this._mcRenderer._mcBgMiddle._y = this._mcRenderer._mcBgRight._y = 0;
      this._mcRenderer._mcUpLeft._x = this._mcRenderer._mcUpLeft._y = this._mcRenderer._mcUpMiddle._y = this._mcRenderer._mcUpRight._y = 0;
      this._mcRenderer._mcBgMiddle._x = this._mcRenderer._mcUpMiddle._x = _loc3_;
      this._mcRenderer._mcBgRight._x = this.__width - _loc4_;
      this._mcRenderer._mcBgMiddle._width = this.__width - _loc3_ - _loc4_;
   }
   function draw()
   {
      var _loc3_ = this.getStyle();
      var _loc2_ = this._mcRenderer._mcBgLeft;
      var _loc4_;
      for(var k in _loc2_)
      {
         _loc4_ = k.split("_")[0];
         this.setMovieClipColor(_loc2_[k],_loc3_[_loc4_ + "color"]);
      }
      _loc2_ = this._mcRenderer._mcBgMiddle;
      var _loc5_;
      for(var k in _loc2_)
      {
         _loc5_ = k.split("_")[0];
         this.setMovieClipColor(_loc2_[k],_loc3_[_loc5_ + "color"]);
      }
      _loc2_ = this._mcRenderer._mcBgRight;
      var _loc6_;
      for(var k in _loc2_)
      {
         _loc6_ = k.split("_")[0];
         this.setMovieClipColor(_loc2_[k],_loc3_[_loc6_ + "color"]);
      }
      _loc2_ = this._mcRenderer._mcUpLeft;
      var _loc7_;
      for(var k in _loc2_)
      {
         _loc7_ = k.split("_")[0];
         this.setMovieClipColor(_loc2_[k],_loc3_[_loc7_ + "color"]);
      }
      _loc2_ = this._mcRenderer._mcUpMiddle;
      var _loc8_;
      for(var k in _loc2_)
      {
         _loc8_ = k.split("_")[0];
         this.setMovieClipColor(_loc2_[k],_loc3_[_loc8_ + "color"]);
      }
      _loc2_ = this._mcRenderer._mcUpRight;
      var _loc9_;
      for(var k in _loc2_)
      {
         _loc9_ = k.split("_")[0];
         this.setMovieClipColor(_loc2_[k],_loc3_[_loc9_ + "color"]);
      }
   }
   function hideBackground(mcRenderer)
   {
      mcRenderer._mcBgLeft._visible = false;
      mcRenderer._mcBgMiddle._visible = false;
      mcRenderer._mcBgRight._visible = false;
   }
   function applyUberValue()
   {
      if(this._mcRendererUber == undefined)
      {
         this.attachMovie(this._sRenderer,"_mcRendererUber",20);
         this.hideBackground(this._mcRendererUber);
         this._mcRendererUber._mcUpLeft._xscale = this._mcRenderer._mcUpLeft._xscale;
         this._mcRendererUber._mcUpLeft._yscale = this._mcRenderer._mcUpLeft._yscale;
         this._mcRendererUber._mcUpRight._xscale = this._mcRenderer._mcUpRight._xscale;
         this._mcRendererUber._mcUpRight._yscale = this._mcRenderer._mcUpRight._yscale;
         this._mcRendererUber._mcUpMiddle._yscale = this._mcRenderer._mcUpMiddle._yscale;
         this._mcRendererUber._mcUpLeft._x = this._mcRenderer._mcUpLeft._x;
         this._mcRendererUber._mcUpMiddle._x = this._mcRenderer._mcUpMiddle._x;
         this._mcRendererUber._mcUpLeft._y = this._mcRendererUber._mcUpMiddle._y = this._mcRendererUber._mcUpRight._y = 0;
      }
      this.colorUber("_mcUpLeft");
      this.colorUber("_mcUpMiddle");
      this.colorUber("_mcUpRight");
      var _loc2_ = this._nUberValue - this._nMinimum;
      var _loc3_ = _loc2_ > 0 && this._nMaximum > this._nMinimum;
      this._mcRendererUber._mcUpLeft._visible = _loc3_;
      this._mcRendererUber._mcUpMiddle._visible = _loc3_;
      this._mcRendererUber._mcUpRight._visible = _loc3_;
      if(!_loc3_)
      {
         return;
      }
      var _loc4_ = this._mcRenderer._mcBgLeft._width;
      var _loc5_ = Math.floor(_loc2_ / (this._nMaximum - this._nMinimum) * (this.__width - 2 * _loc4_));
      this._mcRendererUber._mcUpMiddle._width = _loc5_ + 0.5;
      this._mcRendererUber._mcUpRight._x = _loc5_ + _loc4_;
   }
   function colorUber(sPart)
   {
      var _loc3_ = this._mcRendererUber[sPart];
      var _loc4_ = this.getStyle();
      for(var k in _loc3_)
      {
         this.setMovieClipColor(_loc3_[k],_loc4_["uber" + k.split("_")[0] + "color"]);
      }
   }
   function hideUp(bHide)
   {
      this._mcRenderer._mcUpLeft._visible = !bHide;
      this._mcRenderer._mcUpMiddle._visible = !bHide;
      this._mcRenderer._mcUpRight._visible = !bHide;
   }
   function applyValue()
   {
      var _loc2_ = this._mcRenderer._mcBgLeft._width;
      var _loc3_ = this._mcRenderer._mcBgLeft._width;
      var _loc4_ = this._nValue - this._nMinimum;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      if(_loc4_ == 0)
      {
         this.hideUp(true);
      }
      else
      {
         this.hideUp(false);
         _loc5_ = this._nMaximum - this._nMinimum;
         _loc6_ = this.__width - _loc2_ - _loc3_;
         _loc7_ = Math.floor(_loc4_ / _loc5_ * _loc6_);
         this._mcRenderer._mcUpMiddle._width = _loc7_;
         this._mcRenderer._mcUpRight._x = _loc7_ + _loc2_;
      }
   }
   function setEnabled()
   {
      if(this._bEnabled)
      {
         this.onRollOver = function()
         {
            this.dispatchEvent({type:"over"});
         };
         this.onRollOut = function()
         {
            this.dispatchEvent({type:"out"});
         };
      }
      else
      {
         this.onRollOver = undefined;
         this.onRollOut = undefined;
      }
   }
}
