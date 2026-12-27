class dofus.graphics.gapi.ui.prism.PrismItem extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnLocate;
   var _lblArea;
   var _lblCost;
   var _lblName;
   var _ldrUnderAttack;
   var _mcKamas;
   var _oItem;
   var addToQueue;
   var api;
   // Le nom laisse la place à l'icône d'un prisme attaqué
   static var NAME_WIDTH = 214;
   static var NAME_WIDTH_UNDER_ATTACK = 198;
   function PrismItem()
   {
      super();
      this.api = _global.API;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(!bUsed && this._lblCost.text == undefined)
      {
         return undefined;
      }
      this._oItem = oItem;
      this._lblName.text = !bUsed ? "" : oItem.name;
      this._lblArea.text = !bUsed ? "" : oItem.areaName;
      this._lblCost.text = !bUsed ? "" : dofus.graphics.gapi.ui.waypoints.WaypointsItem.getCostText(oItem.cost);
      this._btnLocate.label = !bUsed ? "" : "[" + oItem.coordinates + "]";
      this._btnLocate._visible = bUsed;
      this._mcKamas._visible = bUsed && oItem.cost > 0;
      this._ldrUnderAttack._visible = bUsed && oItem.attackNear;
      this._lblName.width = !oItem.attackNear ? NAME_WIDTH : NAME_WIDTH_UNDER_ATTACK;
   }
   function init()
   {
      super.init(false);
      this._mcKamas._visible = false;
      this._btnLocate._visible = false;
      this._ldrUnderAttack._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnLocate.addEventListener("click",this);
      this._ldrUnderAttack.addEventListener("over",this);
      this._ldrUnderAttack.addEventListener("out",this);
   }
   function click(oEvent)
   {
      this.api.ui.loadUIAutoHideComponent("MapExplorer","MapExplorer",{mapID:this._oItem.mapID});
   }
   function over(oEvent)
   {
      this.api.ui.showTooltip(this.api.lang.getText("CONQUEST_NEAR_PRISM_UNDER_ATTACK"),oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
