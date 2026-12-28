class ank.gapi.controls.ToolTip extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _mcBackground;
   var _sText;
   var _tfText;
   var _tfTextFormat;
   var _visible;
   var _parent;
   var _x;
   var _y;
   var addToQueue;
   var createEmptyMovieClip;
   var createTextField;
   var drawRoundRect;
   var gapi;
   var getStyle;
   var initialized;
   var removeMovieClip;
   var setSize;
   static var CLASS_NAME = "ToolTip";
   static var MAX_WIDTH = 250;
   static var OFFSET = 14;
   static var H_PADDING = 2;
   static var RIGHT_MARGIN = 6;
   static var TEXT_MARGIN = 10;
   static var TEXT_X = 2.5;
   static var TEXT_Y = 2.4;
   static var CORNER_RADIUS = 3;
   function ToolTip()
   {
      super();
   }
   function set text(sText)
   {
      this._sText = sText;
      if(this.initialized)
      {
         this.layoutContent();
         this.placeToolTip();
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this._visible = false;
      this.createEmptyMovieClip("_mcBackground",10);
      this.createTextField("_tfText",20,0,0,MAX_WIDTH,100);
      this._tfText.wordWrap = true;
      this._tfText.selectable = false;
      this._tfText.autoSize = "left";
      this._tfText.multiline = true;
      this._tfText.html = true;
      this.addToQueue({object:this,method:this.layoutContent});
      this.addToQueue({object:this,method:this.displayToolTip});
      Key.addListener(this);
   }
   // Comme dans Dofus Retro (EMU129-150), l'infobulle suit la souris : la place demandée par l'appelant ne compte plus
   function placeToolTip()
   {
      var nMouseX = this._parent._xmouse;
      var nMouseY = this._parent._ymouse;
      var nMinX = this.gapi.getMinX(nMouseX);
      var nMaxX = this.gapi.getMaxX(nMouseX);
      var nMaxY = this.gapi.screenHeight;
      var nLeft = nMouseX + H_PADDING;
      var nTop = nMouseY + OFFSET;
      if(nLeft + this.__width > nMaxX - RIGHT_MARGIN)
      {
         nLeft = nMouseX - this.__width - H_PADDING;
         if(nLeft <= nMinX)
         {
            nLeft = nMaxX - this.__width - H_PADDING;
         }
      }
      if(nTop + this.__height > nMaxY)
      {
         nTop = nMouseY - this.__height - H_PADDING;
         if(nTop <= 0)
         {
            nTop = nMaxY - this.__height - H_PADDING;
         }
      }
      this._x = nLeft;
      this._y = nTop;
   }
   function displayToolTip()
   {
      this.placeToolTip();
      this._visible = true;
   }
   function draw()
   {
      var _loc2_ = this.getStyle();
      this._tfTextFormat = new TextFormat();
      this._tfTextFormat.font = _loc2_.font;
      this._tfTextFormat.size = _loc2_.size;
      this._tfTextFormat.color = _loc2_.color;
      this._tfText.embedFonts = _loc2_.embedfonts;
      this._tfText.antiAliasType = _loc2_.antialiastype;
      if(this.initialized)
      {
         this.layoutContent();
      }
   }
   function layoutContent()
   {
      var _loc2_ = this.getStyle();
      this._tfText.htmlText = this._sText;
      this._tfText.setTextFormat(this._tfTextFormat);
      this.setSize(this._tfText.textWidth + TEXT_MARGIN,this._tfText.textHeight + TEXT_MARGIN);
      this._tfText._x = TEXT_X;
      this._tfText._y = TEXT_Y;
      this._mcBackground.clear();
      this.drawRoundRect(this._mcBackground,0,0,this.__width,this.__height,CORNER_RADIUS,_loc2_.bgcolor,_loc2_.bgalpha);
   }
   function onMouseMove()
   {
      if(this._visible)
      {
         this.placeToolTip();
      }
   }
   function onKeyDown()
   {
      this.removeMovieClip();
   }
   function onMouseDown()
   {
      this.removeMovieClip();
   }
}
