class ank.gapi.controls.list.DefaultCellRenderer extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _lblText;
   var _mcIcon;
   static var ICON_OFFSET = 18;
   var attachMovie;
   var getStyle;
   function DefaultCellRenderer()
   {
      super();
   }
   function setState(sState)
   {
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(bUsed)
      {
         this._lblText.text = sSuggested;
         this.showIcon(oItem.icon);
      }
      else if(this._lblText.text != undefined)
      {
         this._lblText.text = "";
         this.showIcon(undefined);
      }
   }
   // Icône devant le texte, comme dans Dofus Retro (EMU129-144)
   function showIcon(sSymbol)
   {
      this._mcIcon.removeMovieClip();
      this._lblText._x = sSymbol == undefined ? 0 : ICON_OFFSET;
      if(sSymbol != undefined)
      {
         this.attachMovie(sSymbol,"_mcIcon",100);
         var oBounds = this._mcIcon.getBounds(this._mcIcon);
         this._mcIcon._x = ICON_OFFSET / 2 - (oBounds.xMin + oBounds.xMax) / 2;
         this._mcIcon._y = this._lblText._y + 9 - (oBounds.yMin + oBounds.yMax) / 2;
      }
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.attachMovie("Label","_lblText",10,{styleName:this.getStyle().defaultstyle});
   }
   function size()
   {
      super.size();
      this._lblText.setSize(this.__width,this.__height);
   }
   function draw()
   {
      var _loc2_ = this.getStyle();
      this._lblText.styleName = _loc2_.defaultstyle;
   }
}
