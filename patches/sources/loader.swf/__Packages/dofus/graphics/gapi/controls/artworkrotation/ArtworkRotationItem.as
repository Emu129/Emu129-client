class dofus.graphics.gapi.controls.artworkrotation.ArtworkRotationItem extends ank.gapi.core.UIBasicComponent
{
   var _ldrArtwork;
   var _mcAlphaMask;
   var _nScale;
   var _nSex;
   var _oLastTransform;
   var onEnterFrame;
   static var CLASS_NAME = "ArtworkRotationItem";
   static var RED = [0,45,89,134,178];
   static var GREEN = [0,35,70,106,141];
   static var BLUE = [0,25,50,75,100];
   static var PERCENT = [100,75,50,25,0];
   function ArtworkRotationItem()
   {
      super();
      this._mcAlphaMask._visible = false;
   }
   function set sex(nSex)
   {
      this._nSex = Number(nSex);
   }
   function set scale(nScale)
   {
      this._nScale = Number(nScale);
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function loadArtwork(nClassID)
   {
      var _loc3_ = dofus.Constants.GUILDS_BIG_PATH + nClassID + this._nSex + ".swf";
      this._ldrArtwork.addEventListener("initialization",this);
      this._ldrArtwork.contentPath = _loc3_;
      this._mcAlphaMask.cacheAsBitmap = true;
      this._mcAlphaMask._xscale = this._mcAlphaMask._yscale = 85;
      this._ldrArtwork.setMask(this._mcAlphaMask);
   }
   function colorize(bNoTransform, bAnimation)
   {
      if(bAnimation == undefined)
      {
         bAnimation = false;
      }
      var nLen = RED.length;
      var cTmp = new Color(this._ldrArtwork);
      var oTmp = new Object();
      var nI = !bNoTransform ? 0 : nLen - 1;
      if(!bAnimation)
      {
         oTmp.ra = PERCENT[nI];
         oTmp.rb = RED[nI];
         oTmp.ga = PERCENT[nI];
         oTmp.gb = GREEN[nI];
         oTmp.ba = PERCENT[nI];
         oTmp.bb = BLUE[nI];
         cTmp.setTransform(oTmp);
      }
      else
      {
         var nInc = !bNoTransform ? 1 : -1;
         this.onEnterFrame = function()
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
            oTmp.ra = PERCENT[nI];
            oTmp.rb = RED[nI];
            oTmp.ga = PERCENT[nI];
            oTmp.gb = GREEN[nI];
            oTmp.ba = PERCENT[nI];
            oTmp.bb = BLUE[nI];
            cTmp.setTransform(oTmp);
            nI += nInc;
            if(nI >= nLen || nI < 0)
            {
               this._oLastTransform = oTmp;
               delete this.onEnterFrame;
            }
         };
      }
   }
   function initialization(oEvent)
   {
      oEvent.clip._xscale = oEvent.clip._yscale = this._nScale;
   }
}
