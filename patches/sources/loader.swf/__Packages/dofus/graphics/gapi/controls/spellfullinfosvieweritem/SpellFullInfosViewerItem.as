class dofus.graphics.gapi.controls.spellfullinfosvieweritem.SpellFullInfosViewerItem extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var _ctrSpellArea;
   var _lbl;
   var _lblArea;
   var _ldrElement;
   var _oItem;
   // Largeur du texte quand la zone d'effet prend sa place à droite, et place de cette zone
   static var LABEL_WIDTH = 262;
   static var AREA_WIDTH = 50;
   function SpellFullInfosViewerItem()
   {
      super();
      this._ctrSpellArea._visible = false;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(!bUsed)
      {
         this._oItem = undefined;
         if(this._lbl.text != undefined)
         {
            this._lbl.text = "";
            this._lblArea.text = "";
            this._ldrElement.contentPath = "";
            this._ldrElement._visible = false;
            this._ctrSpellArea._visible = false;
         }
         return undefined;
      }
      this._oItem = oItem;
      var oEffect = oItem.fx != undefined ? oItem.fx : oItem;
      this._lbl.text = oEffect.description != undefined ? oEffect.description : sSuggested;
      var sIcon = oEffect.iconName != undefined ? oEffect.iconName : "";
      this._ldrElement.contentPath = sIcon;
      this._ldrElement._visible = sIcon != "";
      var bArea = oItem.ar > 0;
      this._ctrSpellArea._visible = bArea;
      if(bArea)
      {
         this._ctrSpellArea.contentPath = dofus.Constants.CLIPS_PATH + "emblems/spellareas/" + oItem.at.charCodeAt(0) + ".swf";
         this._ctrSpellArea.addEventListener("over",this);
         this._ctrSpellArea.addEventListener("out",this);
      }
      else
      {
         this._ctrSpellArea.removeEventListener("over",this);
         this._ctrSpellArea.removeEventListener("out",this);
      }
      this._lblArea.text = !bArea ? "" : this.getAreaSize("INFINIT_SHORT");
      this.arrange();
   }
   // Taille de la zone d'effet ; 63 vaut toute la carte
   function getAreaSize(sInfiniteKey)
   {
      return this._oItem.ar != 63 ? String(this._oItem.ar) : _global.API.lang.getText(sInfiniteKey);
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.arrange();
   }
   function arrange()
   {
      this._lbl.setSize(LABEL_WIDTH + (this._oItem.ar > 0 ? 0 : AREA_WIDTH),this.__height);
   }
   function over(oEvent)
   {
      _global.API.ui.showTooltip(_global.API.lang.getText("EFFECT_SHAPE_TYPE_" + this._oItem.at,[this.getAreaSize("INFINIT")]),oEvent.target,-20);
   }
   function out(oEvent)
   {
      _global.API.ui.hideTooltip();
   }
}
