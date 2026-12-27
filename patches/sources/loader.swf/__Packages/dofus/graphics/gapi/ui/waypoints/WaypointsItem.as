class dofus.graphics.gapi.ui.waypoints.WaypointsItem extends ank.gapi.core.UIBasicComponent
{
   var _btnLocate;
   var _lblArea;
   var _lblCost;
   var _lblSubarea;
   var _mcCurrent;
   var _mcKamas;
   var _mcList;
   var _mcRespawn;
   var _oItem;
   var addToQueue;
   // Le nom laisse la place à la marque du zaap de sauvegarde
   static var NAME_WIDTH = 203;
   static var NAME_WIDTH_RESPAWN = 188;
   function WaypointsItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   static function getCostText(nCost)
   {
      return nCost != 0 ? new ank.utils.ExtendedString(nCost).addMiddleChar(_global.API.lang.getConfigText("THOUSAND_SEPARATOR"),3) : "-";
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(bUsed)
      {
         this._oItem = oItem;
         this._lblCost.text = getCostText(oItem.cost);
         this._mcKamas._visible = oItem.cost > 0;
         this._btnLocate.label = "[" + oItem.coordinates + "]";
         this._lblArea.text = oItem.areaName;
         this._lblSubarea.text = oItem.subareaName;
         this._lblSubarea.width = !oItem.isRespawn ? NAME_WIDTH : NAME_WIDTH_RESPAWN;
         this._mcRespawn._visible = oItem.isRespawn;
         this._mcCurrent._visible = oItem.isCurrent;
         this._btnLocate._visible = true;
      }
      else if(this._lblCost.text != undefined)
      {
         this._lblCost.text = "";
         this._lblArea.text = "";
         this._lblSubarea.text = "";
         this._mcKamas._visible = false;
         this._mcRespawn._visible = false;
         this._mcCurrent._visible = false;
         this._btnLocate._visible = false;
      }
   }
   function init()
   {
      super.init(false);
      this._mcRespawn._visible = false;
      this._mcCurrent._visible = false;
      this._mcKamas._visible = false;
      this._btnLocate._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnLocate.addEventListener("click",this);
   }
   function click(oEvent)
   {
      this._mcList.gapi.loadUIAutoHideComponent("MapExplorer","MapExplorer",{mapID:this._oItem.id});
   }
}
