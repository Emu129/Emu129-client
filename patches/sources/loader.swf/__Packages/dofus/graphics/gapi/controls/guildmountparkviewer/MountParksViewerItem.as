class dofus.graphics.gapi.controls.guildmountparkviewer.MountParksViewerItem extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bUsed;
   var _btnLocate;
   var _btnTeleport;
   var _lblArea;
   var _lblMounts;
   var _lblSubArea;
   var _mcList;
   var _oItem;
   var addToQueue;
   var api;
   static var SLOT_COUNT = 20;
   static var SLOTS_BY_ROW = 10;
   function MountParksViewerItem()
   {
      super();
      this.api = _global.API;
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this._bUsed = bUsed;
      if(bUsed)
      {
         this._oItem = oItem;
         this._lblArea.text = oItem.areaName;
         this._lblSubArea.text = oItem.subareaName;
         this._btnLocate.label = "[" + oItem.coordinates + "]";
         this._btnLocate._visible = true;
         this._lblMounts.text = oItem.mounts.length + " / " + oItem.size;
         this._btnTeleport._visible = true;
      }
      else
      {
         this._btnTeleport._visible = false;
         this._btnLocate._visible = false;
         if(this._lblArea.text != undefined)
         {
            this._lblArea.text = "";
            this._lblSubArea.text = "";
            this._lblMounts.text = "";
         }
      }
      this.showMounts(!bUsed ? 0 : oItem.size,oItem.mounts);
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   // Une case par place de l'enclos, les montures du joueur sur un fond à part (EMU129-144)
   function showMounts(nSize, eaMounts)
   {
      var i = 0;
      while(i < SLOT_COUNT)
      {
         var ctr = this["_ctr" + i];
         ctr._visible = i < nSize;
         if(i < nSize)
         {
            var oMount = eaMounts[i];
            ctr._y = nSize <= SLOTS_BY_ROW ? 10.8 : (i < SLOTS_BY_ROW ? 2 : 20);
            ctr.backgroundRenderer = !oMount.isMine ? "UI_MountGridBackground" : "UI_MyMountGridBackground";
            ctr.contentData = oMount == undefined ? undefined : {iconFile:dofus.Constants.GUILDS_MINI_PATH + oMount.gfxID + ".swf",mount:oMount};
            ctr.enabled = true;
         }
         i = i + 1;
      }
   }
   function addListeners()
   {
      this._btnTeleport.addEventListener("click",this);
      this._btnTeleport.addEventListener("over",this);
      this._btnTeleport.addEventListener("out",this);
      this._btnLocate.addEventListener("click",this);
      this._btnLocate.addEventListener("over",this);
      this._btnLocate.addEventListener("out",this);
      var i = 0;
      while(i < SLOT_COUNT)
      {
         this["_ctr" + i].addEventListener("over",this);
         this["_ctr" + i].addEventListener("out",this);
         i = i + 1;
      }
   }
   function over(oEvent)
   {
      var sText;
      switch(oEvent.target)
      {
         case this._btnTeleport:
            sText = this.api.lang.getText("GUILD_FARM_TELEPORT_TOOLTIP");
            break;
         case this._btnLocate:
            sText = this.api.lang.getText("LOCATE");
            break;
         default:
            var oMount = oEvent.target.contentData.mount;
            if(oMount == undefined)
            {
               sText = this.api.lang.getText("CUSTOM_SET_EMPTY_SLOT");
            }
            else
            {
               sText = oMount.modelName + " (" + oMount.name + ") " + this.api.lang.getText(oMount.sex == 0 ? "ANIMAL_MEN" : "ANIMAL_WOMEN") + "\n" + this.api.lang.getText("OWNER_WORD") + " : " + oMount.ownerName;
            }
      }
      this.api.ui.showTooltip(sText,oEvent.target,-20);
   }
   function click(oEvent)
   {
      if(!this._bUsed)
      {
         return undefined;
      }
      switch(oEvent.target)
      {
         case this._btnTeleport:
            this.api.network.Guild.teleportToGuildFarm(this._oItem.mapID);
            break;
         case this._btnLocate:
            this._mcList.gapi.loadUIComponent("MapExplorer","MapExplorer",{mapID:this._oItem.mapID});
         default:
            return;
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
