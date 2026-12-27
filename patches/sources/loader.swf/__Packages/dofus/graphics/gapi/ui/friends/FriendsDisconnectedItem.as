class dofus.graphics.gapi.ui.friends.FriendsDisconnectedItem extends ank.gapi.core.UIBasicComponent
{
   var _btnEdit;
   var _btnRemove;
   var _lblName;
   var _mcList;
   var _oItem;
   var addToQueue;
   var api;
   function FriendsDisconnectedItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      if(bUsed)
      {
         this._oItem = oItem;
         this._lblName.text = oItem.account;
         this._btnRemove._visible = true;
         this._btnEdit._visible = oItem.type != undefined;
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._btnRemove._visible = false;
         this._btnEdit._visible = false;
      }
   }
   function remove()
   {
      this._oItem.owner.removeFriend(this._oItem.name);
   }
   function init()
   {
      super.init(false);
      this._btnRemove._visible = false;
      this._btnEdit._visible = false;
      this.api = this._mcList.gapi.api;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnRemove.addEventListener("click",this);
      this._btnRemove.addEventListener("over",this);
      this._btnRemove.addEventListener("out",this);
      this._btnEdit.addEventListener("click",this);
      this._btnEdit.addEventListener("over",this);
      this._btnEdit.addEventListener("out",this);
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnEdit)
      {
         dofus.graphics.gapi.ui.friends.SocialNote.edit(this.api,this._oItem,this);
         return undefined;
      }
      this._mcList._parent._parent.removeFriend("*" + this._oItem.account);
   }
   function over(oEvent)
   {
      this.api.ui.showTooltip(this.api.lang.getText(oEvent.target != this._btnEdit ? "REMOVE_PLAYER_FROM_LIST" : "EDIT_PERSONAL_NOTE"),oEvent.target,20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
   function save(oEvent)
   {
      dofus.graphics.gapi.ui.friends.SocialNote.store(this.api,this._oItem,oEvent.text);
   }
}
