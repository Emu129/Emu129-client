// Ligne d'un droit dans la fiche d'un membre de la guilde (EMU129-144)
class dofus.graphics.gapi.controls.guildmembersviewer.MemberRightItem extends ank.gapi.core.UIBasicComponent
{
   var _btnRight;
   var _lblRight;
   var _mcList;
   var _oItem;
   var addToQueue;
   function MemberRightItem()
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
      this._btnRight._visible = bUsed;
      if(bUsed)
      {
         this._lblRight.text = oItem.label;
         this._btnRight.selected = oItem.hasRight;
         this._btnRight.enabled = oItem.isEditable;
      }
      else if(this._lblRight.text != undefined)
      {
         this._lblRight.text = "";
      }
   }
   function init()
   {
      super.init(false);
      this._btnRight._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnRight.addEventListener("click",this);
   }
   function click(oEvent)
   {
      this._oItem.hasRight = this._btnRight.selected;
      this._mcList.gapi.getUIComponent("GuildMemberInfos").setRight(this._oItem.value,this._oItem.hasRight);
   }
}
