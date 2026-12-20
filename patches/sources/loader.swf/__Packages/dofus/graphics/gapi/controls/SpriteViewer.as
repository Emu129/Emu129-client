class dofus.graphics.gapi.controls.SpriteViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _alpha;
   var _ldrSpriteA;
   var _ldrSpriteB;
   var _mcCurrentSprite;
   var _mcInteraction;
   var _mcOtherSprite;
   var _mcSpriteA;
   var _mcSpriteB;
   var _nInterval;
   var _oSpriteData;
   var _parent;
   var addToQueue;
   var initialized;
   var mcOther;
   var onEnterFrame;
   static var CLASS_NAME = "SpriteViewer";
   var REFRESH_DELAY = 500;
   var SPRITE_ANIMS = ["StaticF","StaticR","StaticL","WalkF","RunF","Anim2R","Anim2L"];
   var _bEnableBlur = true;
   var _nZoom = 200;
   var _bAllowAnimations = true;
   var _bUseSingleLoader = false;
   var _bNoDelay = false;
   var _nSpriteAnimIndex = 0;
   var _bCurrentSprite = false;
   var _nAttempts = 10;
   function SpriteViewer()
   {
      super();
   }
   function get spriteData()
   {
      return this._oSpriteData;
   }
   function set spriteData(oData)
   {
      this._oSpriteData = oData;
      if(this.initialized)
      {
         this.addSpriteListeners();
         this.refreshDisplay();
      }
   }
   function get enableBlur()
   {
      return this._bEnableBlur;
   }
   function set enableBlur(bState)
   {
      this._bEnableBlur = bState;
      this._mcSpriteA.onEnterFrame = this._mcSpriteB.onEnterFrame = undefined;
      if(!this._bCurrentSprite)
      {
         this._mcSpriteB._alpha = 100;
      }
      else
      {
         this._mcSpriteA._alpha = 100;
      }
      if(this._bCurrentSprite)
      {
         this._mcSpriteB._alpha = 0;
      }
      else
      {
         this._mcSpriteA._alpha = 0;
      }
   }
   function get zoom()
   {
      return this._nZoom;
   }
   function set zoom(nValue)
   {
      this._nZoom = nValue;
      if(this.initialized)
      {
         this.refreshDisplay();
      }
   }
   function get allowAnimations()
   {
      return this._bAllowAnimations;
   }
   function set allowAnimations(bState)
   {
      this._bAllowAnimations = bState;
      this._mcInteraction._visible = bState;
   }
   function get noDelay()
   {
      return this._bNoDelay;
   }
   function set noDelay(bState)
   {
      this._bNoDelay = bState;
   }
   function get spriteAnims()
   {
      return this.SPRITE_ANIMS;
   }
   function set spriteAnims(a)
   {
      this.SPRITE_ANIMS = a;
   }
   function get refreshDelay()
   {
      return this.REFRESH_DELAY;
   }
   function set refreshDelay(n)
   {
      this.REFRESH_DELAY = n;
   }
   function get useSingleLoader()
   {
      return this._bUseSingleLoader;
   }
   function set useSingleLoader(b)
   {
      this._bUseSingleLoader = b;
   }
   function refreshDisplay()
   {
      if(this._nInterval > 0)
      {
         _global.clearInterval(this._nInterval);
      }
      if(this._bNoDelay)
      {
         this.beginDisplay();
      }
      else
      {
         this._nInterval = _global.setInterval(this,"beginDisplay",this.REFRESH_DELAY);
      }
   }
   function getColor(nIndex)
   {
      return this._oSpriteData["color" + nIndex] != undefined ? this._oSpriteData["color" + nIndex] : -1;
   }
   function setColor(nIndex, nValue)
   {
      this._oSpriteData["color" + nIndex] = nValue;
      this.updateSprite();
   }
   function setColors(oColors)
   {
      this._oSpriteData.color1 = oColors.color1;
      this._oSpriteData.color2 = oColors.color2;
      this._oSpriteData.color3 = oColors.color3;
      this.updateSprite();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.refreshDisplay});
   }
   function addListeners()
   {
      this._ldrSpriteA.addEventListener("initialization",this);
      this._ldrSpriteB.addEventListener("initialization",this);
      this.addSpriteListeners();
      this._mcInteraction.onRelease = function()
      {
         this._parent.click({target:this});
      };
   }
   function addSpriteListeners()
   {
      this._oSpriteData.addEventListener("gfxFileChanged",this);
      this._oSpriteData.addEventListener("accessoriesChanged",this);
   }
   function beginDisplay()
   {
      _global.clearInterval(this._nInterval);
      this._nInterval = 0;
      if(this._oSpriteData == undefined)
      {
         return undefined;
      }
      var _loc2_;
      var _loc3_;
      if(this._bEnableBlur && !this._bUseSingleLoader)
      {
         _loc2_ = !this._bCurrentSprite ? this._ldrSpriteB : this._ldrSpriteA;
         this._bCurrentSprite = !this._bCurrentSprite;
         _loc3_ = !this._bCurrentSprite ? this._mcSpriteB : this._mcSpriteA;
      }
      else if(this._bUseSingleLoader)
      {
         _loc2_ = this._ldrSpriteA;
         this._bCurrentSprite = false;
      }
      else
      {
         _loc2_ = !this._bCurrentSprite ? this._ldrSpriteB : this._ldrSpriteA;
      }
      _loc2_.forceReload = true;
      _loc2_.contentPath = this._oSpriteData.gfxFile;
   }
   function attachAnimation(nIndex)
   {
      var _loc3_ = this._mcSpriteA != undefined ? !!this._mcSpriteA.attachMovie(this.SPRITE_ANIMS[nIndex],"mcAnim",10) : true;
      var _loc4_ = this._mcSpriteB != undefined ? !!this._mcSpriteB.attachMovie(this.SPRITE_ANIMS[nIndex],"mcAnim",10) : true;
      return _loc3_ && _loc4_;
   }
   function applyZoom()
   {
      if(this._mcSpriteA != undefined)
      {
         this._mcSpriteA._xscale = this._mcSpriteA._yscale = this._nZoom;
      }
      if(this._mcSpriteB != undefined)
      {
         this._mcSpriteB._xscale = this._mcSpriteB._yscale = this._nZoom;
      }
   }
   function playNextAnim(nStartingIndex)
   {
      if(nStartingIndex == undefined || _global.isNaN(nStartingIndex))
      {
         nStartingIndex = this._nSpriteAnimIndex;
      }
      this._nSpriteAnimIndex = nStartingIndex;
      this._mcSpriteA.mcAnim.removeMovieClip();
      this._mcSpriteB.mcAnim.removeMovieClip();
      var _loc3_ = this.attachAnimation(this._nSpriteAnimIndex);
      if(!_loc3_ && --this._nAttempts)
      {
         this.addToQueue({object:this,method:this.playNextAnim,params:[this._nSpriteAnimIndex]});
         return undefined;
      }
      this._nSpriteAnimIndex = this._nSpriteAnimIndex + 1;
      if(this._nSpriteAnimIndex > this.SPRITE_ANIMS.length)
      {
         this._nSpriteAnimIndex = 0;
      }
      this._nAttempts = 10;
      if(!_loc3_)
      {
         this.playNextAnim(this._nSpriteAnimIndex);
         return undefined;
      }
      this.applyZoom();
   }
   function updateSprite()
   {
      this._mcSpriteA.mcAnim.removeMovieClip();
      this._mcSpriteB.mcAnim.removeMovieClip();
      this.attachAnimation(this._nSpriteAnimIndex - 1);
      this.applyZoom();
   }
   function destroy()
   {
      _global.clearInterval(this._nInterval);
      this._nInterval = 0;
   }
   function initialization(oEvent)
   {
      var _loc0_;
      switch(oEvent.target._name)
      {
         case "_ldrSpriteA":
            this._mcSpriteA = _loc0_ = oEvent.clip;
            this._mcCurrentSprite = _loc0_;
            this._mcOtherSprite = this._mcSpriteB;
            break;
         case "_ldrSpriteB":
            this._mcSpriteB = _loc0_ = oEvent.clip;
            this._mcCurrentSprite = _loc0_;
            this._mcOtherSprite = this._mcSpriteA;
      }
      this.api.colors.addSprite(oEvent.target,this._oSpriteData);
      this.applyZoom();
      if(this._bEnableBlur)
      {
         this._mcOtherSprite._alpha = 100;
         this._mcCurrentSprite._alpha = 0;
         this._mcCurrentSprite.mcOther = this._mcOtherSprite;
         this._mcCurrentSprite.onEnterFrame = function()
         {
            // 60 images/s (EMU129-55) : n'avance qu'une image sur trois, au rythme 1.29 de 20 images/s
            if(_global.EMU_FRAMERATE_60)
            {
               this._nEmuFrameSkip = ((this._nEmuFrameSkip | 0) + 1) % 3;
               if(this._nEmuFrameSkip != 0)
               {
                  return undefined;
               }
            }
            this._alpha += 10;
            this.mcOther._alpha -= 30;
            if(this._alpha >= 100 && this.mcOther._alpha <= 0)
            {
               this._alpha = 100;
               this.mcOther._alpha = 0;
               this.onEnterFrame = undefined;
            }
         };
      }
      else
      {
         this._mcCurrentSprite._alpha = 100;
         if(this._mcOtherSprite != undefined)
         {
            this._mcOtherSprite._alpha = 0;
         }
      }
      this.addToQueue({object:this,method:this.playNextAnim,params:[this._nSpriteAnimIndex - 1]});
   }
   function click(oEvent)
   {
      this.playNextAnim();
   }
   function gfxFileChanged(oEvent)
   {
      this.refreshDisplay();
   }
   function accessoriesChanged(oEvent)
   {
      this.refreshDisplay();
   }
}
