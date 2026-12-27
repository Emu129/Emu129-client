class dofus.graphics.gapi.ui.friends.FriendsConnectedItem extends ank.gapi.core.UIBasicComponent
{
   var _btnEdit;
   var _btnRemove;
   var _lblLevel;
   var _lblName;
   var _ldrAlignement;
   var _ldrGuild;
   var _mcFight;
   var _mcList;
   var _oItem;
   var addToQueue;
   var api;
   function FriendsConnectedItem()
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
         // Le compte et la note sont dans l'infobulle (EMU129-144)
         this._lblName.text = oItem.name;
         if(oItem.level != undefined)
         {
            this._lblLevel.text = oItem.level;
         }
         else
         {
            this._lblLevel.text = "";
         }
         this._mcFight._visible = oItem.state == "IN_MULTI";
         this._ldrGuild.contentPath = dofus.Constants.GUILDS_MINI_PATH + oItem.gfxID + ".swf";
         if(oItem.alignement != -1)
         {
            this._ldrAlignement.contentPath = dofus.Constants.ALIGNMENTS_MINI_PATH + oItem.alignement + ".swf";
         }
         else
         {
            this._ldrAlignement.contentPath = "";
         }
         this._btnRemove._visible = true;
         this._btnEdit._visible = oItem.type != undefined;
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._lblLevel.text = "";
         this._ldrAlignement.contentPath = "";
         this._mcFight._visible = false;
         this._ldrGuild.contentPath = "";
         this._btnRemove._visible = false;
         this._btnEdit._visible = false;
      }
   }
   function init()
   {
      super.init(false);
      this._mcFight._visible = false;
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
      var ref = this;
      this._mcFight.onRollOver = function()
      {
         ref.over({target:this});
      };
      this._mcFight.onRollOut = function()
      {
         ref.out({target:this});
      };
      this._mcFight.onRelease = function()
      {
         ref.click({target:this});
      };
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._mcFight:
            this.api.network.GameActions.watchPlayerFight(this._oItem.id);
            break;
         case this._btnEdit:
            dofus.graphics.gapi.ui.friends.SocialNote.edit(this.api,this._oItem,this);
            break;
         default:
            this._mcList._parent._parent.removeFriend(this._oItem.account == undefined ? this._oItem.name : "*" + this._oItem.account);
      }
   }
   function over(oEvent)
   {
      var sTooltip;
      var mcAnchor = oEvent.target;
      switch(oEvent.target)
      {
         case this._mcFight:
            sTooltip = this.api.lang.getText("CLICK_TO_JOIN_AS_SPECTATOR");
            break;
         case this._btnRemove:
            sTooltip = this.api.lang.getText("REMOVE_PLAYER_FROM_LIST");
            break;
         case this._btnEdit:
            sTooltip = this.api.lang.getText("EDIT_PERSONAL_NOTE");
            break;
         default:
            sTooltip = dofus.graphics.gapi.ui.friends.SocialNote.getTooltip(this.api,this._oItem);
            mcAnchor = this;
      }
      this.api.ui.showTooltip(sTooltip,mcAnchor,20);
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
