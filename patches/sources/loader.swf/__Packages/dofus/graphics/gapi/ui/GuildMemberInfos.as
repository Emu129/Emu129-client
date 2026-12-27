class dofus.graphics.gapi.ui.GuildMemberInfos extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Fiche d'un membre de la guilde, comme dans Dofus Retro (EMU129-144) : liste défilante des droits, noms de rang
   // choisis par le meneur, personnage du membre
   var _btnCancel;
   var _btnClose;
   var _btnEditGradeName;
   var _btnModify;
   var _btnPercentXP;
   var _btnResetAllRanks;
   var _btnResetRank;
   var _cbRanks;
   var _dgRights;
   var _lblPercentXP;
   var _lblPercentXPValue;
   var _lblRank;
   var _lblRankValue;
   var _lblRights;
   var _mcBackground;
   var _mcInteraction;
   var _mcMask;
   var _nPercentXP;
   var _nRank;
   var _nRights;
   var _oMember;
   var _aRankNames;
   var _svCharacterViewer;
   var _winBg;
   var addToQueue;
   var api;
   var gapi;
   var unloadThis;
   static var CLASS_NAME = "GuildMemberInfos";
   static var BOSS_RANK = 1;
   static var MAX_PERCENT_XP = 90;
   static var MIN_RANK_NAME = 3;
   static var MAX_RANK_NAME = 20;
   static var RANK_NAME_CHARS = "a-z A-Z àáâãäåÀÁÂÃÄÅèéêëËÉÊÈìíîïÌÍÎÏðòóôõöøÐÒÓÔÕÖØùúûüÙÚÛÜýÿÝŸçÇñÑšŠžŽ'\\-";
   // Droits dans l'ordre de la fenêtre, avec leur valeur dans le paquet
   static var RIGHTS = [{name:"GUILD_RIGHTS_BOOST",value:2},{name:"GUILD_RIGHTS_RIGHTS",value:4},{name:"GUILD_RIGHTS_INVIT",value:8},{name:"GUILD_RIGHTS_BANN",value:16},{name:"GUILD_RIGHTS_PERCENTXP",value:32},{name:"GUILD_RIGHT_MANAGE_OWN_XP",value:256},{name:"GUILD_RIGHTS_RANK",value:64},{name:"GUILD_RIGHTS_HIRETAX",value:128},{name:"GUILD_RIGHTS_COLLECT",value:512},{name:"GUILD_RIGHTS_COLLECT_OWN",value:65536},{name:"GUILD_RIGHTS_DEFEND_TAX_PRIORITY",value:32768},{name:"GUILD_RIGHTS_MOUNT_PARK_USE",value:4096},{name:"GUILD_RIGHTS_MOUNT_PARK_ARRANGE",value:8192},{name:"GUILD_RIGHTS_GIVE_BACK_MEMBER_MOUNT",value:16384},{name:"GUILD_RIGHTS_EDIT_GUILD_NOTES",value:131072},{name:"GUILD_RIGHTS_EDIT_GUILD_INFOS",value:262144}];
   function GuildMemberInfos()
   {
      super();
   }
   function set member(oMember)
   {
      this._oMember = oMember;
      this._nRank = oMember.rank;
      this._nPercentXP = oMember.percentxp;
      this._nRights = oMember.rights.value;
      this._aRankNames = [];
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function destroy()
   {
      this.api.datacenter.Player.guildInfos.removeEventListener("modelChanged",this);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this._cbRanks._visible = false;
      this._btnPercentXP._visible = false;
      var bBoss = this.api.datacenter.Player.guildInfos.playerRights.isBoss;
      this._btnEditGradeName._visible = bBoss;
      this._btnResetRank._visible = bBoss;
      this._btnResetAllRanks._visible = bBoss;
   }
   function initTexts()
   {
      this._winBg.title = this._oMember.name + " (" + this.api.lang.getText("LEVEL_SMALL") + " " + this._oMember.level + ")";
      this._btnCancel.label = this.api.lang.getText("CANCEL_SMALL");
      this._btnModify.label = this.api.lang.getText("SAVE");
      this._lblRank.text = this.api.lang.getText("GUILD_RANK");
      this._lblPercentXP.text = this.api.lang.getText("PERCENT_XP_FULL");
      this._lblRights.text = this.api.lang.getText("RIGHTS");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnCancel.addEventListener("click",this);
      this._btnModify.addEventListener("click",this);
      this._btnPercentXP.addEventListener("click",this);
      this._btnEditGradeName.addEventListener("click",this);
      this._btnResetRank.addEventListener("click",this);
      this._btnResetAllRanks.addEventListener("click",this);
      this._cbRanks.addEventListener("itemSelected",this);
      this.api.datacenter.Player.guildInfos.addEventListener("modelChanged",this);
      this._mcInteraction.onRollOver = function()
      {
         this._parent.zoomCharacter(true);
      };
      this._mcInteraction.onRollOut = function()
      {
         this._parent.zoomCharacter(false);
      };
      this._mcInteraction.onRelease = function()
      {
         this._parent._svCharacterViewer.playNextAnim();
      };
   }
   function initData()
   {
      this.showCharacter();
      this.updateRights();
      this.updateRanks();
      this.updateData();
   }
   function updateData()
   {
      var oPlayerRights = this.api.datacenter.Player.guildInfos.playerRights;
      var bOwn = this._oMember.id == this.api.datacenter.Player.ID;
      this._lblPercentXPValue.text = this._nPercentXP + "%";
      this._btnPercentXP._visible = oPlayerRights.isBoss || (oPlayerRights.canManageXPContitribution && !this._oMember.rights.isBoss || oPlayerRights.canManageOwnXPContitribution && bOwn);
      this._btnModify.enabled = this.hasProfileChanged() || this.getRankNameChanges() != "";
   }
   function hasProfileChanged()
   {
      return this._nRank != this._oMember.rank || (this._nPercentXP != this._oMember.percentxp || this._nRights != this._oMember.rights.value);
   }
   function updateRights()
   {
      var oPlayerRights = this.api.datacenter.Player.guildInfos.playerRights;
      var oRights = new dofus.datacenter.GuildRights(this._nRights);
      var bEditable = oPlayerRights.canManageRights && (!oRights.isBoss && this._oMember.id != this.api.datacenter.Player.ID);
      var eaRights = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < RIGHTS.length)
      {
         eaRights.push({label:this.api.lang.getText(RIGHTS[i].name),value:RIGHTS[i].value,hasRight:oRights.has(RIGHTS[i].value),isEditable:bEditable});
         i = i + 1;
      }
      this._dgRights.dataProvider = eaRights;
   }
   function setRight(nValue, bHasRight)
   {
      this._nRights = !bHasRight ? this._nRights & ~nValue : this._nRights | nValue;
      this.updateData();
   }
   function updateRanks()
   {
      var oPlayerRights = this.api.datacenter.Player.guildInfos.playerRights;
      var bEditable = oPlayerRights.isBoss || oPlayerRights.canManageRanks && !this._oMember.rights.isBoss;
      this._cbRanks._visible = bEditable;
      this._lblRankValue._visible = !bEditable;
      this._lblRankValue.text = this.getRankName(this._nRank);
      if(!bEditable)
      {
         return undefined;
      }
      var aRanks = this.api.lang.getRanks().slice();
      aRanks.sortOn("o",Array.NUMERIC);
      var eaRanks = new ank.utils.ExtendedArray();
      var nSelected = -1;
      var i = 0;
      while(i < aRanks.length)
      {
         // Seul le meneur peut céder sa place
         var bBossRank = aRanks[i].i == BOSS_RANK;
         if(!bBossRank || oPlayerRights.isBoss)
         {
            if(aRanks[i].i == this._nRank)
            {
               nSelected = eaRanks.length;
            }
            eaRanks.push({label:this.getRankName(aRanks[i].i),id:aRanks[i].i,icon:!bBossRank ? undefined : "GuildMemberCrown"});
         }
         i = i + 1;
      }
      this._cbRanks.dataProvider = eaRanks;
      this._cbRanks.selectedIndex = nSelected;
   }
   function getRankName(nRank)
   {
      var sName = this._aRankNames[nRank];
      if(sName == undefined)
      {
         return this.api.datacenter.Player.guildInfos.getRankName(nRank);
      }
      return sName != "0" ? sName : this.api.lang.getRankInfos(nRank).n;
   }
   // Paquet des noms changés : « rang;nom » séparés par des barres
   function getRankNameChanges()
   {
      var oGuild = this.api.datacenter.Player.guildInfos;
      var aChanges = [];
      var i = 0;
      while(i < this._aRankNames.length)
      {
         if(this._aRankNames[i] != undefined && this.getRankName(i) != oGuild.getRankName(i))
         {
            aChanges.push(i + ";" + this._aRankNames[i]);
         }
         i = i + 1;
      }
      return aChanges.join("|");
   }
   function setRank(nRank)
   {
      this._nRank = nRank;
      this.updateRanks();
      this.updateData();
   }
   function showCharacter()
   {
      var oSprite = new ank.battlefield.datacenter.Sprite("viewer",ank.battlefield.mc.Sprite,dofus.Constants.CLIPS_PERSOS_PATH + this._oMember.gfx + ".swf",undefined,5);
      oSprite.color1 = this._oMember.color1;
      oSprite.color2 = this._oMember.color2;
      oSprite.color3 = this._oMember.color3;
      oSprite.accessories = this._oMember.accessories;
      this._svCharacterViewer.useSingleLoader = true;
      this._svCharacterViewer.spriteAnims = ["StaticF","StaticR","StaticL"];
      this._svCharacterViewer.spriteData = oSprite;
   }
   function zoomCharacter(bZoomed)
   {
      var nSize = !bZoomed ? 50 : 70;
      this._mcBackground._width = nSize;
      this._mcBackground._height = nSize;
      this._mcMask._width = nSize;
      this._mcMask._height = nSize;
      this._mcInteraction._width = nSize;
      this._mcInteraction._height = nSize;
      this._svCharacterViewer.zoom = !bZoomed ? 100 : 130;
      this._svCharacterViewer._x = !bZoomed ? 190.75 : 200.75;
      this._svCharacterViewer._y = !bZoomed ? -3.25 : 14.15;
   }
   function save()
   {
      var sRankNames = this.getRankNameChanges();
      if(sRankNames != "")
      {
         this.api.network.Guild.editRankName(sRankNames);
      }
      if(this.hasProfileChanged())
      {
         this._oMember.rank = this._nRank;
         this._oMember.rankOrder = this.api.lang.getRankInfos(this._nRank).o;
         this._oMember.percentxp = this._nPercentXP;
         this._oMember.rights.value = this._nRights;
         this.api.network.Guild.changeMemberProfil(this._oMember);
         this.api.datacenter.Player.guildInfos.setMembers();
      }
      this.callClose();
   }
   function itemSelected(oEvent)
   {
      var nRank = this._cbRanks.selectedItem.id;
      if(nRank == BOSS_RANK && this._oMember.rank != BOSS_RANK)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("DO_U_GIVERIGHTS",[this._oMember.name]),"CAUTION_YESNO",{name:"GuildSetBoss",listener:this});
         // Le choix n'est gardé qu'une fois confirmé
         this.updateRanks();
      }
      else
      {
         this.setRank(nRank);
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnCancel":
         case "_btnClose":
            this.callClose();
            break;
         case "_btnModify":
            this.save();
            break;
         case "_btnPercentXP":
            this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:this._nPercentXP,max:MAX_PERCENT_XP,min:0,params:{targetType:"percentXP"}}).addEventListener("validate",this);
            break;
         case "_btnEditGradeName":
            this.gapi.loadUIComponent("PopupText","PopupText",{value:this.getRankName(this._nRank),restrict:RANK_NAME_CHARS,maxChars:MAX_RANK_NAME,params:{targetType:"rankName"}}).addEventListener("validate",this);
            break;
         case "_btnResetRank":
            this.api.kernel.showMessage(this.api.lang.getText("QUESTION"),this.api.lang.getText("DO_U_RESET_RANK"),"CAUTION_YESNO",{name:"GuildResetRank",listener:this});
            break;
         case "_btnResetAllRanks":
            this.api.kernel.showMessage(this.api.lang.getText("QUESTION"),this.api.lang.getText("DO_U_RESET_ALL_RANKS"),"CAUTION_YESNO",{name:"GuildResetAllRanks",listener:this});
         default:
            return;
      }
   }
   function validate(oEvent)
   {
      if(oEvent.params.targetType == "rankName")
      {
         // Les deux signes du paquet ne passent pas le filtre de saisie
         if(oEvent.value.length >= MIN_RANK_NAME)
         {
            this._aRankNames[this._nRank] = oEvent.value;
            this.updateRanks();
         }
      }
      else if(oEvent.value >= 0 && !(oEvent.value > MAX_PERCENT_XP))
      {
         this._nPercentXP = oEvent.value;
      }
      this.updateData();
   }
   function yes(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "AskYesNoGuildResetRank":
            this._aRankNames[this._nRank] = "0";
            break;
         case "AskYesNoGuildResetAllRanks":
            var aRanks = this.api.lang.getRanks();
            var i = 0;
            while(i < aRanks.length)
            {
               this._aRankNames[aRanks[i].i] = "0";
               i = i + 1;
            }
            break;
         default:
            this._nRank = BOSS_RANK;
      }
      this.updateRanks();
      this.updateData();
   }
   function modelChanged(oEvent)
   {
      if(oEvent.eventName == "rank")
      {
         this.updateRanks();
      }
   }
}
