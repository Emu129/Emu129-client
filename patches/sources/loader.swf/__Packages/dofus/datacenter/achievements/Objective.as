// Un objectif d'un succès de Dofus Retro (EMU129-62) : son texte et sa progression
class dofus.datacenter.achievements.Objective extends dofus.utils.ApiElement
{
   var api;
   var dispatchEvent;
   var _bIsFinished;
   var _nGoal;
   var _nID;
   var _nProgression;
   var _nType;
   var _oParameters;
   var _sDescription;
   static var EARN_ACHIEVEMENT_TYPE = 4;
   // Types dont la barre de progression nomme aussi ce qu'il faut faire
   static var NAMED_COUNT_TYPES = "|2|10|12|16|26|31|32|34|36|";
   function Objective(nID, bIsFinished)
   {
      super();
      mx.events.EventDispatcher.initialize(this);
      var oText = this.api.lang.getAchievementObjective(nID);
      this._nID = nID;
      this._nType = oText.t;
      this._oParameters = oText.p;
      this._sDescription = oText.n;
      this._bIsFinished = bIsFinished;
      this._nProgression = 0;
      if(this.api.lang.getAchievementDescription(this._nType).c == true)
      {
         this._nGoal = this._oParameters.count == undefined ? this._oParameters.points : this._oParameters.count;
      }
   }
   function get ID()
   {
      return this._nID;
   }
   function get isFinished()
   {
      return this._bIsFinished;
   }
   function set isFinished(bIsFinished)
   {
      this._bIsFinished = bIsFinished;
      this.dispatchEvent({type:"objectiveChanged"});
   }
   function get progression()
   {
      return this._bIsFinished && this.isCounted ? this._nGoal : this._nProgression;
   }
   function set progression(nProgression)
   {
      this._nProgression = nProgression;
      this._bIsFinished = nProgression >= (!this.isCounted ? 1 : this._nGoal);
      this.dispatchEvent({type:"objectiveChanged"});
   }
   // Nombre à atteindre ; undefined pour un objectif qui se coche
   function get goal()
   {
      return this._nGoal;
   }
   function get isCounted()
   {
      return this._nGoal != undefined;
   }
   function get isNamedCount()
   {
      return this.isCounted && NAMED_COUNT_TYPES.indexOf("|" + this._nType + "|") != -1;
   }
   // Succès à obtenir, pour un objectif qui en demande un autre
   function get achievementID()
   {
      return this._nType != EARN_ACHIEVEMENT_TYPE ? undefined : this._oParameters.achievement;
   }
   function get description()
   {
      if(this._sDescription == undefined || this._sDescription.length == 0)
      {
         this._sDescription = this.describe();
         if(this._sDescription == undefined)
         {
            // Un monstre ou une quête que notre jeu n'a pas
            this._sDescription = "?";
         }
      }
      return this._sDescription;
   }
   function describe()
   {
      var oLang = this.api.lang;
      var oParams = this._oParameters;
      switch(this._nType)
      {
         case 1:
         case 2:
         case 3:
         case 5:
            return oLang.getMonstersText(oParams.monsters[0]).n;
         case EARN_ACHIEVEMENT_TYPE:
            return oLang.getAchievement(oParams.achievement).n;
         case 9:
            return oLang.getQuestText(oParams.quest);
         case 10:
            return oLang.getText("MISSION_CATEGORY_" + oParams.category);
         case 11:
            return oLang.getText("LEVEL") + " " + oParams.level;
         case 13:
            return ank.utils.PatternDecoder.combine(oLang.getText("POINTS",[oParams.points]),null,oParams.points <= 1);
         case 15:
            return oLang.getMapSubAreaName(oParams.subarea);
         case 27:
            return oLang.getText("ITEM_CHARACTERISTICS").split(",")[22] + " " + oParams.level;
         case 31:
         case 32:
            return oLang.getMountText(oParams.model).n;
         case 34:
         case 35:
         case 36:
            return oLang.getItemUnicText(oParams.items[0]).n;
         default:
            return this._nGoal != undefined ? String(this._nGoal) : undefined;
      }
   }
}
