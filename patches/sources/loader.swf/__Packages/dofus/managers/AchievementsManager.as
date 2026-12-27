// Les succès du personnage (EMU129-62). Ils sont créés à la demande : le jeu en a plus de sept cents.
class dofus.managers.AchievementsManager extends dofus.utils.ApiElement
{
   var api;
   var dispatchEvent;
   var _nLastSoundAt;
   var _nScore;
   var _oAchievements;
   var _oIDsByCategory;
   // Plusieurs succès peuvent tomber ensemble : un seul son
   static var SOUND_COOLDOWN = 1000;
   function AchievementsManager()
   {
      super();
      mx.events.EventDispatcher.initialize(this);
      this._oAchievements = {};
      this._nScore = 0;
      this._nLastSoundAt = - SOUND_COOLDOWN;
   }
   // undefined pour un succès que le lang ne connaît pas
   function getAchievement(nID)
   {
      if(this._oAchievements[nID] == undefined && this.api.lang.getAchievement(nID) != undefined)
      {
         this._oAchievements[nID] = new dofus.datacenter.achievements.Achievement(Number(nID));
      }
      return this._oAchievements[nID];
   }
   function getByCategory(nCategoryID, bHideFinished)
   {
      this.indexByCategory();
      var aIDs = this._oIDsByCategory[nCategoryID];
      var aAchievements = [];
      var i = 0;
      while(i < aIDs.length)
      {
         var oAchievement = this.getAchievement(aIDs[i]);
         if(!(bHideFinished && oAchievement.isFinished))
         {
            aAchievements.push(oAchievement);
         }
         i = i + 1;
      }
      return aAchievements;
   }
   function indexByCategory()
   {
      if(this._oIDsByCategory != undefined)
      {
         return undefined;
      }
      this._oIDsByCategory = {};
      var aIDs = this.getSortedIDs(this.api.lang.getAchievements());
      var i = 0;
      while(i < aIDs.length)
      {
         var nCategoryID = this.api.lang.getAchievement(aIDs[i]).c;
         if(this._oIDsByCategory[nCategoryID] == undefined)
         {
            this._oIDsByCategory[nCategoryID] = [];
         }
         this._oIDsByCategory[nCategoryID].push(aIDs[i]);
         i = i + 1;
      }
   }
   function getSortedIDs(oEntries)
   {
      var aIDs = [];
      for(var sID in oEntries)
      {
         if(!_global.isNaN(sID))
         {
            aIDs.push(Number(sID));
         }
      }
      aIDs.sort(Array.NUMERIC);
      return aIDs;
   }
   function getMainCategories()
   {
      var aIDs = this.getSortedIDs(this.api.lang.getAchievementCategories());
      var eaCategories = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < aIDs.length)
      {
         if(this.api.lang.getAchievementCategory(aIDs[i]).p == -1)
         {
            eaCategories.push(new dofus.datacenter.achievements.Category(aIDs[i]));
         }
         i = i + 1;
      }
      return eaCategories;
   }
   function getSubcategories(oCategory)
   {
      var aIDs = oCategory.subcategoryIDs.slice();
      aIDs.sort(Array.NUMERIC);
      var aCategories = [];
      var i = 0;
      while(i < aIDs.length)
      {
         aCategories.push(new dofus.datacenter.achievements.Category(aIDs[i]));
         i = i + 1;
      }
      return aCategories;
   }
   // Succès dont la récompense attend, du plus récent au plus ancien
   function getUnclaimed()
   {
      var eaAchievements = new ank.utils.ExtendedArray();
      for(var sID in this._oAchievements)
      {
         if(this._oAchievements[sID].rewardsAvailable)
         {
            eaAchievements.push(this._oAchievements[sID]);
         }
      }
      eaAchievements.sortOn("finishedAt",Array.NUMERIC | Array.DESCENDING);
      return eaAchievements;
   }
   function get score()
   {
      return this._nScore;
   }
   function set score(nScore)
   {
      this._nScore = nScore;
      this.dispatchEvent({type:"scoreChanged",value:nScore});
   }
   function onRewardsChanged()
   {
      this.refreshRewardsButton();
      this.dispatchEvent({type:"rewardsChanged"});
   }
   // Le bouton cadeau de l'écran n'est là que s'il reste une récompense à prendre
   function refreshRewardsButton()
   {
      if(this.getUnclaimed().length > 0 && this.api.kernel.OptionsManager.getOption("DisplayAchievementButton"))
      {
         this.api.ui.loadUIComponent("AchievementRewards","AchievementRewards",undefined,{bStayIfPresent:true});
      }
      else
      {
         this.api.ui.unloadUIComponent("AchievementRewards");
      }
   }
   function onFinished(oAchievement)
   {
      this.api.kernel.showMessage(undefined,this.api.lang.getText("ACHIEVEMENT_COMPLETED",[this.api.kernel.ChatManager.getLinkAchievement(oAchievement.ID)]),"INFO_CHAT");
      if(this.api.kernel.OptionsManager.getOption("AchievementSound") && getTimer() - this._nLastSoundAt >= SOUND_COOLDOWN)
      {
         this._nLastSoundAt = getTimer();
         this.api.sounds.events.onChatWisper();
      }
      this.dispatchEvent({type:"achievementFinished",achievement:oAchievement});
   }
}
