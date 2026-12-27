// Un succès de Dofus Retro (EMU129-62) : ses textes, ses objectifs, ses récompenses et où en est le personnage
class dofus.datacenter.achievements.Achievement extends dofus.utils.ApiElement
{
   var api;
   var dispatchEvent;
   var _aObjectives;
   var _nFinishedAt;
   var _nID;
   var _oText;
   var _sDescription;
   var _bRewardsClaimed;
   static var ICONS_PATH = "achievements/";
   static var MONSTER_ICONS_PATH = "achievements/monsters/";
   // Types illustrés par un monstre
   static var MONSTER_TYPES = "|1|2|3|5|33|35|";
   function Achievement(nID)
   {
      super();
      mx.events.EventDispatcher.initialize(this);
      this._nID = nID;
      this._oText = this.api.lang.getAchievement(nID);
      this._bRewardsClaimed = true;
   }
   function get ID()
   {
      return this._nID;
   }
   function get name()
   {
      return this._oText.n;
   }
   function get categoryID()
   {
      return this._oText.c;
   }
   function get score()
   {
      return this._oText.s;
   }
   function get iconFile()
   {
      var sPath = MONSTER_TYPES.indexOf("|" + this._oText.t + "|") != -1 ? MONSTER_ICONS_PATH : ICONS_PATH;
      return dofus.Constants.CLIPS_PATH + sPath + this._oText.i + ".swf";
   }
   function get description()
   {
      if(this._sDescription == undefined)
      {
         this._sDescription = this._oText.d;
         if(this._sDescription == undefined || this._sDescription.length == 0)
         {
            this._sDescription = this.describe();
         }
      }
      return this._sDescription;
   }
   function describe()
   {
      var oLang = this.api.lang;
      var sPattern = oLang.getAchievementDescription(this._oText.t).t;
      var aParams = this._oText.p;
      if(aParams == undefined)
      {
         return sPattern;
      }
      var aTexts = [aParams[0]];
      var nCount = aParams[0];
      switch(this._oText.t)
      {
         case 1:
            aTexts = [oLang.getFightChallenge(aParams[0]).n,oLang.getMonstersText(aParams[1]).n];
            nCount = undefined;
            break;
         case 3:
         case 35:
            aTexts = [oLang.getMonstersText(aParams[0]).n];
            nCount = undefined;
            break;
         case 18:
            aTexts = [aParams[0],aParams[1]];
            nCount = aParams[1];
      }
      var sText = ank.utils.PatternDecoder.getDescription(sPattern,aTexts);
      return nCount == undefined || _global.isNaN(nCount) ? sText : ank.utils.PatternDecoder.combine(sText,"n",nCount < 2);
   }
   // Dans l'ordre du jeu ; créés à la demande, un personnage n'ouvre que quelques succès
   function get objectives()
   {
      if(this._aObjectives == undefined)
      {
         this._aObjectives = [];
         var i = 0;
         while(i < this._oText.o.length)
         {
            this._aObjectives.push(new dofus.datacenter.achievements.Objective(this._oText.o[i],this.isFinished));
            i = i + 1;
         }
      }
      return this._aObjectives;
   }
   function get objectivesCount()
   {
      return this._oText.o.length;
   }
   function getObjective(nObjectiveID)
   {
      var i = 0;
      while(i < this.objectives.length)
      {
         if(this.objectives[i].ID == nObjectiveID)
         {
            return this.objectives[i];
         }
         i = i + 1;
      }
      return undefined;
   }
   function get isFinished()
   {
      return this._nFinishedAt != undefined;
   }
   // Heure de fin, en millisecondes
   function get finishedAt()
   {
      return this._nFinishedAt;
   }
   function finish(nFinishedAt)
   {
      this._nFinishedAt = nFinishedAt;
      var i = 0;
      while(i < this._aObjectives.length)
      {
         this._aObjectives[i].isFinished = true;
         i = i + 1;
      }
      this.dispatchEvent({type:"achievementChanged"});
   }
   function get finishedDate()
   {
      if(!this.isFinished)
      {
         return "";
      }
      var dFinished = new Date(this._nFinishedAt);
      return this.pad(dFinished.getDate()) + "/" + this.pad(dFinished.getMonth() + 1) + "/" + this.pad(dFinished.getFullYear() % 100);
   }
   function pad(nValue)
   {
      return nValue < 10 ? "0" + nValue : String(nValue);
   }
   function get rewardsClaimed()
   {
      return this.isFinished && this._bRewardsClaimed;
   }
   function set rewardsClaimed(bRewardsClaimed)
   {
      this._bRewardsClaimed = bRewardsClaimed;
      this.dispatchEvent({type:"achievementChanged"});
   }
   function get rewardsAvailable()
   {
      return this.isFinished && !this._bRewardsClaimed;
   }
   function get kamas()
   {
      return this._oText.r.k;
   }
   function get experience()
   {
      return this._oText.r.xp;
   }
   // Titre puis objets offerts, prêts à être posés dans des cases
   function getRewards()
   {
      var aRewards = [];
      var oRewards = this._oText.r;
      var nTitleID = oRewards.at == undefined ? oRewards.ct : oRewards.at;
      if(nTitleID != undefined)
      {
         var oTitle = this.api.lang.getTitle(nTitleID);
         var bWoman = this.api.datacenter.Player.Sex == 1 && oTitle.tf != undefined;
         // Le serveur donne tous les titres au personnage (type 1), jamais au compte
         aRewards.push({isTitle:true,iconFile:dofus.Constants.CLIPS_PATH + "titles/1.swf",name:!bWoman ? oTitle.t : oTitle.tf});
      }
      for(var sItemID in oRewards.i)
      {
         aRewards.push(new dofus.datacenter.Item(0,Number(sItemID),oRewards.i[sItemID]));
      }
      return aRewards;
   }
}
