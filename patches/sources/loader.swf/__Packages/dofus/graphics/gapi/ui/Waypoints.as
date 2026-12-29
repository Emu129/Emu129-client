class dofus.graphics.gapi.ui.Waypoints extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _btnClose2;
   var _btnSave;
   var _btnTeleport;
   var _eaData;
   var _lblArea;
   var _lblCoords;
   var _lblCost;
   var _lblDescription;
   var _lblName;
   var _lstWaypoints;
   var _oSelected;
   var _sfSearch;
   var _tiSearch;
   var _winBg;
   var addToQueue;
   var api;
   var initialized;
   static var CLASS_NAME = "Waypoints";
   function Waypoints()
   {
      super();
   }
   function set data(eaData)
   {
      this.addToQueue({object:this,method:function(d)
      {
         this._eaData = d;
         if(this.initialized)
         {
            this.initData();
         }
      },params:[eaData]});
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.api.network.Waypoints.leave();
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
      this._winBg.title = this.api.lang.getText("WAYPOINT_LIST");
      this._lblCoords.text = this.api.lang.getText("COORDINATES_SMALL");
      this._lblName.text = this.api.lang.getText("SUBAREA") + " (" + this.api.lang.getText("RESPAWN_SMALL") + ")";
      this._lblCost.text = this.api.lang.getText("COST");
      this._lblArea.text = this.api.lang.getText("AREA");
      this._lblDescription.text = this.api.lang.getText("CLICK_ON_WAYPOINT");
      this._btnClose2.label = this.api.lang.getText("CLOSE");
      this._btnTeleport.label = this.api.lang.getText("TELEPORT");
      this._btnSave.label = this.api.lang.getText("SAVE_ON_WAYPOINT");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnClose2.addEventListener("click",this);
      this._btnTeleport.addEventListener("click",this);
      this._btnSave.addEventListener("click",this);
      this._lstWaypoints.addEventListener("itemSelected",this);
      this._lstWaypoints.addEventListener("itemdblClick",this);
      this._sfSearch.addListeners();
   }
   function initData()
   {
      if(this._eaData != undefined)
      {
         // Ouverte loin d'un zaap (EMU129-375), la liste n'a pas de zaap où se sauvegarder
         this._btnSave.enabled = this._eaData.findFirstItem("isCurrent",true).index != -1;
         this._eaData.sortOn("fieldToSort",Array.CASEINSENSITIVE);
         this.refreshSearch();
      }
   }
   function refreshSearch()
   {
      // La liste remplacée perd sa sélection
      this._oSelected = undefined;
      this._btnTeleport.enabled = false;
      this._lstWaypoints.dataProvider = this._sfSearch.filter(this._eaData,function(oWaypoint)
      {
         return oWaypoint.subareaName + "|" + oWaypoint.areaName;
      });
   }
   // Le personnage vient de se sauvegarder au zaap de cette carte
   function setSavedMap(nMapID)
   {
      var i = 0;
      while(i < this._eaData.length)
      {
         this._eaData[i].isRespawn = this._eaData[i].id == nMapID;
         i = i + 1;
      }
      this.refreshSearch();
   }
   function teleport()
   {
      if(this._oSelected == undefined || this._oSelected.isCurrent)
      {
         return undefined;
      }
      if(this.api.datacenter.Player.Kama < this._oSelected.cost)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("NOT_ENOUGH_RICH"),"ERROR_CHAT");
      }
      else
      {
         this.api.network.Waypoints.use(this._oSelected.id);
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnClose":
         case "_btnClose2":
            this.callClose();
            break;
         case "_btnTeleport":
            this.teleport();
            break;
         case "_btnSave":
            this.api.network.Waypoints.save();
         default:
            return;
      }
   }
   function itemSelected(oEvent)
   {
      this._oSelected = oEvent.row.item;
      this._btnTeleport.enabled = !this._oSelected.isCurrent;
   }
   function itemdblClick(oEvent)
   {
      this.teleport();
   }
}
