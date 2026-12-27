class dofus.graphics.gapi.controls.itemviewer.ItemViewerItem extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _btn;
   var _lbl;
   var _ldr;
   var _mcList;
   var _oItem;
   var addToQueue;
   static var ICON_WIDTH = 17;
   function ItemViewerItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this._oItem = oItem;
      var _loc0_;
      if(bUsed)
      {
         this.showButton(false);
         this.showLoader(false);
         if(oItem instanceof dofus.datacenter.Effect)
         {
            this._lbl.text = oItem.description;
            switch(oItem.operator)
            {
               case "+":
                  this._lbl.styleName = !oItem.isOver ? "GreenLeftSmallLabel" : "GreenLeftSmallBoldLabel";
                  break;
               case "-":
                  this._lbl.styleName = !oItem.isOver ? "RedLeftSmallLabel" : "RedLeftSmallBoldLabel";
                  break;
               default:
                  this._lbl.styleName = "BrownLeftSmallLabel";
            }
            // Dofus Retro (EMU129-135) : gras au-delà de la fourchette du modèle, bleu pour un effet qu'il n'a pas
            if(oItem.isExo)
            {
               this._lbl.styleName = "BlueLeftSmallLabel";
            }
            if((_loc0_ = oItem.type) !== 995)
            {
               this.showButton(false,"");
               this._btn.removeEventListener();
            }
            else
            {
               this.showButton(true,"ItemViewerUseHand");
               this._btn.addEventListener("click",this);
            }
            if(oItem.iconName.length > 0)
            {
               this.showLoader(true,oItem.iconName);
            }
         }
         else
         {
            this._lbl.text = sSuggested;
            this._lbl.styleName = "BrownLeftSmallLabel";
         }
      }
      else if(this._lbl.text != undefined)
      {
         this._lbl.text = "";
         this.showLoader(false,"");
      }
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.arrange();
   }
   function size()
   {
      super.size();
      this.addToQueue({object:this,method:this.arrange});
   }
   function arrange()
   {
      this._lbl.setSize(this.__width - (!this._ldr._visible ? 0 : ICON_WIDTH),this.__height);
   }
   function showButton(bShow, sIcon)
   {
      this._btn._visible = bShow;
      this._btn.icon = sIcon;
      this.moveLabel(!bShow ? 0 : 20);
      if(bShow == false)
      {
         this._btn.removeEventListener("click",this);
      }
   }
   function showLoader(bShow, sIcon)
   {
      this._ldr._visible = bShow;
      this._ldr.contentPath = sIcon;
      this._ldr._x = this.__width - ICON_WIDTH;
      this._lbl.setSize(this.__width - (!bShow ? 0 : ICON_WIDTH),this.__height);
   }
   function moveLabel(x)
   {
      this._lbl._x = x;
   }
   function click()
   {
      this._mcList.gapi.api.network.Mount.data(this._oItem.param1,this._oItem.param2);
   }
}
