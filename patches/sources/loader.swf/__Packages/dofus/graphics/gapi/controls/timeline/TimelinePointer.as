class dofus.graphics.gapi.controls.timeline.TimelinePointer extends ank.gapi.core.UIBasicComponent
{
   var _destX;
   var _x;
   var _xscale;
   var _yscale;
   var onEnterFrame;
   static var CLASS_NAME = "Timeline";
   function TimelinePointer()
   {
      super();
   }
   function moveTween(destX, destScale)
   {
      var nDir = destX <= this._x ? -1 : 1;
      var i = 0;
      this._destX = destX;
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
         i++;
         this._x += i * i * nDir;
         this._xscale += (destScale - this._xscale) / 2;
         this._yscale += (destScale - this._yscale) / 2;
         if(this._x * nDir > this._destX * nDir)
         {
            this._x = this._destX;
            this._xscale = destScale;
            this._yscale = destScale;
            delete this.onEnterFrame;
         }
      };
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
}
