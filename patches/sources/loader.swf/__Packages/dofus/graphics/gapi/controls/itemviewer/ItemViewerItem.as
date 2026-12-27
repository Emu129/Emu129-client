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
            if(oItem.element != undefined)
            {
               switch(oItem.element)
               {
                  case "W":
                     this.showLoader(true,"IconWaterDommage");
                     break;
                  case "F":
                     this.showLoader(true,"IconFireDommage");
                     break;
                  case "E":
                     this.showLoader(true,"IconEarthDommage");
                     break;
                  case "A":
                     this.showLoader(true,"IconAirDommage");
                     break;
                  case "N":
                     this.showLoader(true,"IconNeutralDommage");
               }
            }
            else
            {
               switch(Number(oItem.characteristic))
               {
                  case 13:
                     this.showLoader(true,"IconWaterBonus");
                     break;
                  case 35:
                     this.showLoader(true,"IconWater");
                     break;
                  case 15:
                     this.showLoader(true,"IconFireBonus");
                     break;
                  case 34:
                     this.showLoader(true,"IconFire");
                     break;
                  case 10:
                     this.showLoader(true,"IconEarthBonus");
                     break;
                  case 33:
                     this.showLoader(true,"IconEarth");
                     break;
                  case 14:
                     this.showLoader(true,"IconAirBonus");
                     break;
                  case 36:
                     this.showLoader(true,"IconAir");
                     break;
                  case 37:
                     this.showLoader(true,"IconNeutral");
                     break;
                  case 1:
                     this.showLoader(true,"Star");
                     break;
                  case 11:
                     this.showLoader(true,"IconVita");
                     break;
                  case 12:
                     this.showLoader(true,"IconWisdom");
                     break;
                  case 44:
                     this.showLoader(true,"IconInit");
                     break;
                  case 48:
                     this.showLoader(true,"IconPP");
                     break;
                  case 2:
                     this.showLoader(true,"KamaSymbol");
                     break;
                  case 23:
                     this.showLoader(true,"IconMP");
               }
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
