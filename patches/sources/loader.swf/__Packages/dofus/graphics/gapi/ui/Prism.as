// Liste des prismes où se téléporter, comme dans Dofus Retro (EMU129-141).
class dofus.graphics.gapi.ui.Prism extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _btnClose2;
   var _btnTeleport;
   var _eaData;
   var _lblArea;
   var _lblCoords;
   var _lblCost;
   var _lblName;
   var _lblPrismNotice;
   var _lstPrism;
   var _oSelected;
   var _sfSearch;
   var _tiSearch;
   var _winBg;
   var addToQueue;
   var api;
   static var CLASS_NAME = "Prism";
   function Prism()
   {
      super();
   }
   function set data(eaData)
   {
      this._eaData = eaData;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.api.network.Subway.prismLeave();
      return true;
   }
   function createChildren()
   {
      this._sfSearch = new dofus.graphics.gapi.controls.SearchField(this,this.api,this._tiSearch);
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function initTexts()
   {
      this._winBg.title = this.api.lang.getText("PRISM_LIST");
      this._lblPrismNotice.text = this.api.lang.getText("PRISM_NOTICE");
      this._lblName.text = this.api.lang.getText("SUBAREA");
      this._lblArea.text = this.api.lang.getText("AREA");
      this._lblCoords.text = this.api.lang.getText("COORDINATES_SMALL");
      this._lblCost.text = this.api.lang.getText("COST");
      this._btnClose2.label = this.api.lang.getText("CLOSE");
      this._btnTeleport.label = this.api.lang.getText("TELEPORT");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnClose2.addEventListener("click",this);
      this._btnTeleport.addEventListener("click",this);
      this._lstPrism.addEventListener("itemSelected",this);
      this._lstPrism.addEventListener("itemdblClick",this);
      this._sfSearch.addListeners();
   }
   function initData()
   {
      this._eaData.sortOn("fieldToSort",Array.CASEINSENSITIVE);
      this.refreshSearch();
   }
   function refreshSearch()
   {
      this._lstPrism.dataProvider = this._sfSearch.filter(this._eaData,function(oPrism)
      {
         return oPrism.name + "|" + oPrism.areaName;
      });
   }
   function teleport()
   {
      if(this._oSelected == undefined)
      {
         return undefined;
      }
      if(this.api.datacenter.Player.Kama < this._oSelected.cost)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("NOT_ENOUGH_RICH"),"ERROR_CHAT");
      }
      else
      {
         this.api.network.Subway.prismUse(this._oSelected.mapID);
      }
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnTeleport)
      {
         this.teleport();
      }
      else
      {
         this.callClose();
      }
   }
   function itemSelected(oEvent)
   {
      this._oSelected = oEvent.row.item;
      this._btnTeleport.enabled = true;
   }
   function itemdblClick(oEvent)
   {
      this.teleport();
   }
}
