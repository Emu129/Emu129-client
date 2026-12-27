// Récompenses de succès en attente, à prendre une par une ou toutes d'un coup (EMU129-62)
class dofus.graphics.gapi.ui.AchievementRewardsViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bgWindow;
   var _btnClose;
   var _btnGetAll;
   var _lblRemaining;
   var _lstAchievements;
   var addToQueue;
   var api;
   var gapi;
   var unloadThis;
   static var CLASS_NAME = "AchievementRewardsViewer";
   function AchievementRewardsViewer()
   {
      super();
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
      this.gapi.hideTooltip();
      this.manager.removeEventListener("rewardsChanged",this);
   }
   function get manager()
   {
      return this.api.datacenter.Player.Achievements;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.rewardsChanged});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnGetAll.addEventListener("click",this);
      this.manager.addEventListener("rewardsChanged",this);
   }
   function initTexts()
   {
      this._bgWindow.title = this.api.lang.getText("UNCLAIMED_REWARDS");
      this._btnGetAll.label = this.api.lang.getText("GET_ALL");
   }
   function rewardsChanged()
   {
      var eaAchievements = this.manager.getUnclaimed();
      if(eaAchievements.length == 0)
      {
         this.callClose();
         return undefined;
      }
      this._lstAchievements.dataProvider = eaAchievements;
      this._lblRemaining.text = ank.utils.PatternDecoder.combine(this.api.lang.getText("REMAINING_REWARDS",[eaAchievements.length]),"n",eaAchievements.length < 2);
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClose)
      {
         this.callClose();
         return undefined;
      }
      var mcQuestion = this.gapi.loadUIComponent("AskYesNo","AskYesNoGetAll",{title:this.api.lang.getText("QUESTION"),text:this.api.lang.getText("ASK_AVAILABLE_REWARDS_GET_ALL")});
      mcQuestion.addEventListener("yes",this);
   }
   function yes()
   {
      dofus.graphics.gapi.ui.achievements.RewardSlots.claim(this.api,dofus.aks.Achievements.ALL);
   }
}
