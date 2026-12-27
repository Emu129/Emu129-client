// Cases des récompenses d'un succès et son bouton « Récupérer », communs aux deux fenêtres des succès (EMU129-62)
class dofus.graphics.gapi.ui.achievements.RewardSlots
{
   var _aSlots;
   var _btnClaim;
   var _oAchievement;
   var _oApi;
   static var SLOTS = 6;
   static var CLAIMED_BORDER = "UI_AchievementRewardContainerBorder";
   function RewardSlots(oApi, mcOwner)
   {
      this._oApi = oApi;
      this._btnClaim = mcOwner._btnGetReward;
      this._aSlots = [];
      var i = 1;
      while(i <= SLOTS)
      {
         this._aSlots.push(mcOwner["_ctr" + i]);
         i = i + 1;
      }
   }
   function addListeners()
   {
      var aComponents = this._aSlots.concat([this._btnClaim]);
      var i = 0;
      while(i < aComponents.length)
      {
         aComponents[i].addEventListener("click",this);
         aComponents[i].addEventListener("over",this);
         aComponents[i].addEventListener("out",this);
         i = i + 1;
      }
   }
   function show(oAchievement)
   {
      this._oAchievement = oAchievement;
      var aRewards = oAchievement.getRewards();
      var i = 0;
      while(i < SLOTS)
      {
         var oReward = aRewards[i];
         this._aSlots[i].contentData = oReward;
         this._aSlots[i].label = oReward.Quantity > 1 ? String(oReward.Quantity) : "";
         this._aSlots[i].enabled = oReward != undefined;
         i = i + 1;
      }
      this.refreshState();
   }
   function refreshState()
   {
      this._btnClaim._visible = this._oAchievement.rewardsAvailable;
      var i = 0;
      while(i < SLOTS)
      {
         var bClaimed = this._oAchievement.rewardsClaimed && this._aSlots[i].contentData != undefined;
         this._aSlots[i].borderRenderer = !bClaimed ? "" : CLAIMED_BORDER;
         i = i + 1;
      }
   }
   static function claim(oApi, nAchievementID)
   {
      if(oApi.datacenter.Game.isFight)
      {
         oApi.kernel.showMessage(undefined,oApi.lang.getText("CANT_BECAUSE_BUSY"),"ERROR_CHAT");
         return undefined;
      }
      oApi.network.Achievements.claimReward(nAchievementID);
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClaim)
      {
         claim(this._oApi,this._oAchievement.ID);
         return undefined;
      }
      var oReward = oEvent.target.contentData;
      if(oReward != undefined && !oReward.isTitle)
      {
         dofus.graphics.gapi.controls.encyclopedia.LootFrame.click(this._oApi,oReward);
      }
   }
   function over(oEvent)
   {
      if(oEvent.target == this._btnClaim)
      {
         this._oApi.ui.showTooltip(this._oApi.lang.getText("GET_ITEM"),oEvent.target,-20);
         return undefined;
      }
      var oReward = oEvent.target.contentData;
      if(oReward.isTitle)
      {
         this._oApi.ui.showTooltip(this._oApi.lang.getText("TITLE") + " : " + oReward.name + "\n\n" + this._oApi.lang.getText("TITLE_ABOUT_TYPE_1"),oEvent.target,-20);
      }
      else if(oReward != undefined)
      {
         oReward.showDetailedTooltip(oEvent.target);
      }
   }
   function out()
   {
      this._oApi.ui.hideTooltip();
   }
}
