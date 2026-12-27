// Onglet Informations de la guilde, comme dans Dofus Retro (EMU129-144) : une page écrite par la guilde
class dofus.graphics.gapi.controls.GuildInformationsViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnCancel;
   var _btnEditInformations;
   var _btnSave;
   var _lblDescription;
   var _lblLatestUpdate;
   var _ldrHelp;
   var _mcEditMode;
   var _taGuildInformations;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "GuildInformationsViewer";
   function GuildInformationsViewer()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this._lblLatestUpdate._visible = false;
   }
   function destroy()
   {
      this.api.datacenter.Player.guildInfos.removeEventListener("rightsChanged",this);
      this.gapi.getUIComponent("Banner").chatAutoFocus = true;
      this.gapi.hideTooltip();
   }
   function initTexts()
   {
      this._lblDescription.text = this.api.lang.getText("GUILD_HOUSE_DISPLAY_EMBLEM_FOR_GUILD");
      this._btnEditInformations.label = this.api.lang.getText("MODIFY");
      this._btnCancel.label = this.api.lang.getText("CANCEL_SMALL");
      this._btnSave.label = this.api.lang.getText("SAVE");
   }
   function addListeners()
   {
      this._btnEditInformations.addEventListener("click",this);
      this._btnCancel.addEventListener("click",this);
      this._btnSave.addEventListener("click",this);
      this._ldrHelp.addEventListener("over",this);
      this._ldrHelp.addEventListener("out",this);
      this.api.datacenter.Player.guildInfos.addEventListener("rightsChanged",this);
      this._taGuildInformations._tText.restrict = dofus.Constants.CHAT_ALLOWED_CHARACTERS;
      this.rightsChanged();
      this.setEditor(false);
   }
   function rightsChanged(oEvent)
   {
      this._btnEditInformations.enabled = this.api.datacenter.Player.guildInfos.playerRights.canEditGuildInformations;
   }
   function updateData()
   {
      if(this._mcEditMode._visible)
      {
         return undefined;
      }
      var oInformations = this.api.datacenter.Player.guildInfos.informations;
      this._taGuildInformations.text = this.isEmpty() ? this.api.lang.getText("GUILD_INFORMATIONS_EMPTY") : oInformations.text;
      this._lblLatestUpdate.text = this.api.lang.getText("MESSAGE_EDITED",[oInformations.date,oInformations.author]);
      this._lblLatestUpdate._visible = oInformations.author != undefined && oInformations.author != "";
   }
   function isEmpty()
   {
      var sText = this.api.datacenter.Player.guildInfos.informations.text;
      return sText == undefined || sText == "";
   }
   function setEditor(bEditing)
   {
      this.gapi.getUIComponent("Banner").chatAutoFocus = !bEditing;
      this._taGuildInformations.html = !bEditing;
      this._taGuildInformations.editable = bEditing;
      this._mcEditMode._visible = bEditing;
      this._btnCancel._visible = bEditing;
      this._btnSave._visible = bEditing;
      this._btnEditInformations._visible = !bEditing;
      if(bEditing)
      {
         if(this.isEmpty())
         {
            this._taGuildInformations.text = "";
         }
         Selection.setFocus(this._taGuildInformations._tText);
         Selection.setSelection(this._taGuildInformations._tText.length,this._taGuildInformations._tText.length);
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnEditInformations":
            this.setEditor(true);
            break;
         case "_btnCancel":
            this.setEditor(false);
            this.updateData();
            break;
         case "_btnSave":
            this.api.network.Guild.editInfos(this._taGuildInformations.text);
            this.setEditor(false);
         default:
            return;
      }
   }
   function over(oEvent)
   {
      this.gapi.showTooltip(this.api.lang.getText("GUILD_INFORMATIONS_HELP"),this._ldrHelp,-20);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
