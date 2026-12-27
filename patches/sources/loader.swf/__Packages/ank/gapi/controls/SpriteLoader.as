// Montre un personnage, un monstre ou une monture dans une fenêtre, à ses couleurs (Dofus Retro, EMU129-145).
// L'image est centrée et posée en bas du cadre ; elle prend l'animation demandée.
class ank.gapi.controls.SpriteLoader extends ank.gapi.controls.Loader
{
   var _oSpriteData;
   var _sAnimation;
   var _bFlip = false;
   static var CLASS_NAME = "SpriteLoader";
   static var ANIMATION_DEPTH = 10;
   static var NO_COLOR = -1;
   function SpriteLoader()
   {
      super();
   }
   function init()
   {
      this._oSpriteData = {color1:NO_COLOR,color2:NO_COLOR,color3:NO_COLOR};
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      super.createChildren();
      _global.GAC.addSprite(this,this._oSpriteData);
   }
   function set gfxID(nGfxID)
   {
      if(!(nGfxID > 0))
      {
         return;
      }
      super.contentPath = dofus.Constants.CLIPS_PERSOS_PATH + nGfxID + ".swf";
   }
   function set animation(sAnimation)
   {
      this._sAnimation = sAnimation;
      this.refreshSprite();
   }
   function set flip(bFlip)
   {
      this._bFlip = bFlip;
      // Avant la première image, size() perdrait la taille donnée au composant
      if(this._bLoaded)
      {
         this.size();
      }
   }
   // Trois couleurs, en tableau ou séparées par des virgules ; -1 garde la couleur d'origine
   function set colors(aColors)
   {
      var aValues = typeof aColors == "string" ? String(aColors).split(",") : aColors;
      var i = 0;
      while(i < 3)
      {
         this._oSpriteData["color" + (i + 1)] = aValues[i] == undefined ? NO_COLOR : Number(aValues[i]);
         i = i + 1;
      }
      this.refreshSprite();
   }
   function refreshSprite()
   {
      if(!this._bLoaded)
      {
         return undefined;
      }
      var mcContent = this.holder_mc.content_mc;
      mcContent.attachMovie(this._sAnimation,"mcAnim",ANIMATION_DEPTH);
      // La taille n'est connue qu'une fois l'animation dessinée
      this.addToQueue({object:this,method:this.size});
   }
   function size()
   {
      super.size();
      var mcContent = this.holder_mc.content_mc;
      if(!this._bLoaded || !(mcContent._width > 0))
      {
         return undefined;
      }
      this.holder_mc._xscale = 100;
      this.holder_mc._yscale = 100;
      this.holder_mc._x = 0;
      this.holder_mc._y = 0;
      var oBounds = mcContent.getBounds(mcContent);
      var nWidth = oBounds.xMax - oBounds.xMin;
      var nHeight = oBounds.yMax - oBounds.yMin;
      var nScale = Math.min(this.__width / nWidth,this.__height / nHeight);
      mcContent._xscale = (this._bFlip ? -100 : 100) * nScale;
      mcContent._yscale = 100 * nScale;
      var nLeft = this._bFlip ? - oBounds.xMax : oBounds.xMin;
      mcContent._x = (this.__width - nWidth * nScale) / 2 - nLeft * nScale;
      mcContent._y = this.__height - oBounds.yMax * nScale;
   }
   function onLoadInit(mc)
   {
      super.onLoadInit(mc);
      this.refreshSprite();
   }
}
