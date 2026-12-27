class dofus.graphics.gapi.controls.guildmembersviewer.GuildMembersViewerMember extends ank.gapi.core.UIBasicComponent
{
   var _btnBann;
   var _btnProfil;
   var _lblAchievementScore;
   var _lblLevel;
   var _lblName;
   var _lblPercentXP;
   var _lblRank;
   var _lblWinXP;
   var _ldrAlignement;
   var _ldrGuild;
   var _mcCrown;
   var _mcFight;
   var _mcList;
   var _mcOffline;
   var _mcOver;
   var _nRankX;
   var _oItem;
   var addToQueue;
   var ftgt = 150;
   static var CROWN_WIDTH = 13;
   function GuildMembersViewerMember()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      var _loc5_;
      if(bUsed)
      {
         this._oItem = oItem;
         _loc5_ = this._mcList.gapi.api.datacenter.Player.guildInfos.playerRights;
         var sSeparator = this._mcList.gapi.api.lang.getConfigText("THOUSAND_SEPARATOR");
         this._lblName.text = oItem.name;
         this._lblRank.text = this._mcList.gapi.api.datacenter.Player.guildInfos.getRankName(oItem.rank);
         this._lblLevel.text = oItem.level;
         this._lblPercentXP.text = oItem.percentxp + "%";
         this._lblWinXP.text = new ank.utils.ExtendedString(oItem.winxp).addMiddleChar(sSeparator,3);
         this._lblAchievementScore.text = new ank.utils.ExtendedString(oItem.achievementScore).addMiddleChar(sSeparator,3);
         this.showCrown(oItem.rights.isBoss);
         this._btnBann._visible = oItem.isLocalPlayer || _loc5_.canBann;
         this._btnProfil._visible = true;
         this._ldrGuild.contentPath = dofus.Constants.GUILDS_MINI_PATH + oItem.gfx + ".swf";
         this._mcFight._visible = oItem.state == 2;
         this._mcOffline._visible = oItem.state == 0;
         this._mcOver.hint = oItem.lastConnection;
         this._ldrAlignement.contentPath = dofus.Constants.ALIGNMENTS_MINI_PATH + oItem.alignement + ".swf";
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._lblRank.text = "";
         this._lblLevel.text = "";
         this._lblPercentXP.text = "";
         this._lblWinXP.text = "";
         this._lblAchievementScore.text = "";
         this.showCrown(false);
         this._btnBann._visible = false;
         this._btnProfil._visible = false;
         this._ldrGuild.contentPath = "";
         this._ldrAlignement.contentPath = "";
         this._mcFight._visible = false;
         this._mcOffline._visible = false;
         delete this._mcOver.onRollOver;
         delete this._mcOver.onRollOut;
      }
   }
   function init()
   {
      super.init(false);
      this._btnBann._visible = false;
      this._btnProfil._visible = false;
      this._mcFight._visible = false;
      this._mcOffline._visible = false;
   }
   // Couronne devant le rang du meneur, comme dans Dofus Retro (EMU129-144)
   function showCrown(bShow)
   {
      this._lblRank._x = this._nRankX + (!bShow ? 0 : CROWN_WIDTH);
      if(bShow && this._mcCrown == undefined)
      {
         this.attachMovie("GuildMemberCrown","_mcCrown",100,{_x:this._nRankX + 7,_y:9});
      }
      this._mcCrown._visible = bShow;
   }
   function createChildren()
   {
      this._nRankX = this._lblRank._x;
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnBann.addEventListener("click",this);
      this._btnProfil.addEventListener("click",this);
      // L'icône de combat propose de regarder le combat du membre
      this._mcFight.onRollOver = function()
      {
         this._parent._mcList.gapi.showTooltip(this._parent._mcList.gapi.api.lang.getText("CLICK_TO_JOIN_AS_SPECTATOR"),this,-20);
      };
      this._mcFight.onRollOut = function()
      {
         this._parent._mcList.gapi.hideTooltip();
      };
      this._mcFight.onRelease = function()
      {
         this._parent._mcList.gapi.api.network.GameActions.watchPlayerFight(this._parent._oItem.id);
      };
   }
   function click(oEvent)
   {
      var _loc3_;
      var _loc4_;
      switch(oEvent.target._name)
      {
         case "_btnBann":
            _loc3_ = this._mcList.gapi.api;
            _loc4_ = _loc3_.datacenter.Player.guildInfos.members.length;
            if(this._oItem.rights.isBoss && _loc4_ > 1)
            {
               this._mcList.gapi.api.kernel.showMessage(undefined,_loc3_.lang.getText("GUILD_BOSS_CANT_BE_BANN"),"ERROR_BOX");
            }
            else if(this._oItem.isLocalPlayer)
            {
               this._mcList.gapi.api.kernel.showMessage(undefined,_loc3_.lang.getText("DO_U_DELETE_YOU") + (_loc4_ <= 1 ? "\n" + _loc3_.lang.getText("DELETE_GUILD_CAUTION") : ""),"CAUTION_YESNO",{name:"DeleteMember",listener:this,params:{name:this._oItem.name}});
            }
            else
            {
               this._mcList.gapi.api.kernel.showMessage(undefined,_loc3_.lang.getText("DO_U_DELETE_MEMBER",[this._oItem.name]),"CAUTION_YESNO",{name:"DeleteMember",listener:this,params:{name:this._oItem.name}});
            }
            break;
         case "_btnProfil":
            this._mcList.gapi.loadUIComponent("GuildMemberInfos","GuildMemberInfos",{member:this._oItem});
         default:
            return;
      }
   }
   function yes(oEvent)
   {
      this._mcList.gapi.api.network.Guild.bann(oEvent.params.name);
   }
   function over(oEvent)
   {
      if(this._oItem.state != 0)
      {
         return undefined;
      }
      var _loc3_ = this._mcList.gapi.api;
      var _loc4_ = this._oItem.lastConnection;
      var _loc5_ = Math.floor(_loc4_ / (24 * 31));
      _loc4_ -= _loc5_ * 24 * 31;
      var _loc6_ = Math.floor(_loc4_ / 24);
      _loc4_ -= _loc6_ * 24;
      var _loc7_ = _loc4_;
      if(_loc5_ < 0)
      {
         _loc5_ = 0;
         _loc6_ = 0;
         _loc7_ = 0;
      }
      var _loc8_ = " " + _loc3_.lang.getText("AND") + " ";
      var _loc9_ = "";
      var _loc10_;
      var _loc11_;
      var _loc12_;
      if(_loc5_ > 0 && _loc6_ == 0)
      {
         _loc9_ += _loc5_ + " " + ank.utils.PatternDecoder.combine(_loc3_.lang.getText("MONTHS"),"m",_loc5_ == 1);
      }
      else if(_loc5_ > 0)
      {
         _loc10_ = ank.utils.PatternDecoder.combine(_loc3_.lang.getText("MONTHS"),"m",_loc5_ == 1);
         _loc11_ = ank.utils.PatternDecoder.combine(_loc3_.lang.getText("DAYS"),"m",_loc6_ == 1);
         _loc9_ += _loc5_ + " " + _loc10_ + _loc8_ + _loc6_ + " " + _loc11_;
      }
      else if(_loc6_ != 0)
      {
         _loc12_ = ank.utils.PatternDecoder.combine(_loc3_.lang.getText("DAYS"),"m",_loc6_ == 1);
         _loc9_ += _loc6_ + " " + _loc12_;
      }
      else
      {
         _loc9_ += _loc3_.lang.getText("A_CONNECTED_TODAY");
      }
      _loc3_.ui.showTooltip(_loc3_.lang.getText("GUILD_LAST_CONNECTION",[_loc9_]),this._mcOver,-20);
   }
   function out(oEvent)
   {
      this._mcList.gapi.api.ui.hideTooltip();
   }
}
