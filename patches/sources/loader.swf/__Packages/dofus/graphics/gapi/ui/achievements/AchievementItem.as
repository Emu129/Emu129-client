// Un succès de la liste (EMU129-62). Déplié, il montre ses objectifs puis ses récompenses.
class dofus.graphics.gapi.ui.achievements.AchievementItem extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bExpanded;
   var _btnToggle;
   var _lblDescription;
   var _lblFinishedDate;
   var _lblName;
   var _lblScore;
   var _ldrIcon;
   var _mcDetails;
   var _mcWindow;
   var _oAchievement;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var getNextHighestDepth;
   var gotoAndStop;
   static var HEIGHT = 50;
   static var OBJECTIVE_HEIGHT = 20;
   static var REWARDS_HEIGHT = 60;
   // Une description sur deux lignes remonte sous le nom
   static var LONG_DESCRIPTION_HEIGHT = 20;
   static var LONG_DESCRIPTION_SHIFT = 8;
   function AchievementItem()
   {
      super();
      this.refreshState();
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
      this._lblName.text = this._oAchievement.name;
      this._lblScore.text = String(this._oAchievement.score);
      this._lblDescription.text = this._oAchievement.description;
      if(this._lblDescription.textHeight > LONG_DESCRIPTION_HEIGHT)
      {
         this._lblDescription._y -= LONG_DESCRIPTION_SHIFT;
         this._lblDescription.setPreferedSize("left");
      }
      this._ldrIcon.contentPath = this._oAchievement.iconFile;
      this._btnToggle.addEventListener("click",this);
      this._btnToggle.addEventListener("over",this);
      this._btnToggle.addEventListener("out",this);
      this._oAchievement.addEventListener("achievementChanged",this);
      this.achievementChanged();
   }
   function onUnload()
   {
      this._oAchievement.removeEventListener("achievementChanged",this);
   }
   function get achievement()
   {
      return this._oAchievement;
   }
   function get isExpanded()
   {
      return this._bExpanded;
   }
   function get totalHeight()
   {
      return !this._bExpanded ? HEIGHT : HEIGHT + this._oAchievement.objectivesCount * OBJECTIVE_HEIGHT + REWARDS_HEIGHT;
   }
   function achievementChanged()
   {
      this._lblFinishedDate.text = this._oAchievement.finishedDate;
      this.refreshState();
   }
   // Le fond suit l'état : en cours, récompense à prendre, terminé
   function refreshState()
   {
      if(!this._oAchievement.isFinished)
      {
         this.gotoAndStop("unfinished");
      }
      else
      {
         this.gotoAndStop(!this._oAchievement.rewardsAvailable ? "claimed" : "unclaimed");
      }
   }
   function toggle()
   {
      this._bExpanded = !this._bExpanded;
      this._mcDetails.removeMovieClip();
      if(!this._bExpanded)
      {
         return undefined;
      }
      this._mcDetails = this.createEmptyMovieClip("_mcDetails",this.getNextHighestDepth());
      this._mcDetails._y = HEIGHT;
      var aObjectives = this._oAchievement.objectives;
      var i = 0;
      while(i < aObjectives.length)
      {
         this._mcDetails.attachMovie(this.getObjectiveSymbol(aObjectives[i]),"_mcObjective" + i,i,{_y:i * OBJECTIVE_HEIGHT,_oObjective:aObjectives[i]});
         i = i + 1;
      }
      this._mcDetails.attachMovie("AchievementItemRewards","_mcRewards",i,{_y:i * OBJECTIVE_HEIGHT,_oAchievement:this._oAchievement});
   }
   function getObjectiveSymbol(oObjective)
   {
      if(!oObjective.isCounted)
      {
         return "AchievementObjectiveCheckboxItem";
      }
      return !oObjective.isNamedCount ? "AchievementObjectiveProgressBarItem" : "AchievementObjectiveProgressBarDetailsItem";
   }
   function over()
   {
      this._mcWindow.overAchievement = this._oAchievement;
   }
   function out()
   {
      this._mcWindow.overAchievement = undefined;
   }
   function click()
   {
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
      {
         this.api.kernel.GameManager.insertAchievementInChat(this._oAchievement);
         return undefined;
      }
      this.toggle();
      this._mcWindow.layoutItems();
   }
}
