// Récompenses d'un succès déplié, sous ses objectifs (EMU129-62)
class dofus.graphics.gapi.ui.achievements.AchievementRewardsPanel extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _lblKama;
   var _lblRewards;
   var _lblWinXP;
   var _oAchievement;
   var _oSlots;
   var addToQueue;
   var api;
   function AchievementRewardsPanel()
   {
      super();
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initData});
   }
   function initData()
   {
      var sSeparator = this.api.lang.getConfigText("THOUSAND_SEPARATOR");
      this._lblRewards.text = this.api.lang.getText("QUESTS_REWARDS");
      this._lblWinXP.text = new ank.utils.ExtendedString(this._oAchievement.experience).addMiddleChar(sSeparator,3);
      this._lblKama.text = new ank.utils.ExtendedString(this._oAchievement.kamas).addMiddleChar(sSeparator,3);
      this._oSlots = new dofus.graphics.gapi.ui.achievements.RewardSlots(this.api,this);
      this._oSlots.addListeners();
      this._oSlots.show(this._oAchievement);
      this._oAchievement.addEventListener("achievementChanged",this);
   }
   function achievementChanged()
   {
      this._oSlots.refreshState();
   }
   function onUnload()
   {
      this._oAchievement.removeEventListener("achievementChanged",this);
   }
}
