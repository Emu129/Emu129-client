class dofus.datacenter.FightChallengeData extends Object
{
   // Succès dont ce challenge est l'épreuve ; undefined pour un challenge ordinaire (EMU129-62)
   var achievementIDs;
   var basicDropBonus;
   var basicXpBonus;
   var description;
   var iconPath;
   var id;
   var showTarget;
   var state;
   var targetId;
   var teamDropBonus;
   var teamXpBonus;
   function FightChallengeData(id, showTarget, targetId, basicXpBonus, teamXpBonus, basicDropBonus, teamDropBonus, state)
   {
      super();
      if(_global.isNaN(state))
      {
         this.state = 0;
      }
      else
      {
         this.state = state;
      }
      this.id = id;
      this.showTarget = showTarget;
      this.targetId = targetId;
      this.basicXpBonus = basicXpBonus;
      this.teamXpBonus = teamXpBonus;
      this.basicDropBonus = basicDropBonus;
      this.teamDropBonus = teamDropBonus;
      var _loc11_ = dofus.utils.Api(_global.API);
      var _loc12_ = _loc11_.datacenter.Sprites.getItemAt(targetId).name + " (" + _loc11_.lang.getText("LEVEL_SMALL") + " " + _loc11_.datacenter.Sprites.getItemAt(targetId).mc.data.Level + ")";
      this.description = _loc11_.lang.getFightChallenge(id).d.split("%1").join(_loc12_);
      this.iconPath = dofus.Constants.FIGHT_CHALLENGE_PATH + _loc11_.lang.getFightChallenge(id).g + ".swf";
   }
   static function createTrial(nID, bShowTarget, nTargetID, nState, nAchievementID)
   {
      var oTrial = new dofus.datacenter.FightChallengeData(nID,bShowTarget,nTargetID,0,0,0,0,nState);
      oTrial.achievementIDs = [nAchievementID];
      return oTrial;
   }
   function get isTrial()
   {
      return this.achievementIDs != undefined;
   }
   // Une épreuve commune à plusieurs succès n'a pas de fiche à ouvrir
   function get canOpenAchievement()
   {
      return this.achievementIDs.length == 1;
   }
   function get achievementNames()
   {
      var sNames = "";
      var i = 0;
      while(i < this.achievementIDs.length)
      {
         sNames += _global.API.lang.getText("ACHIEVEMENT") + " : " + _global.API.lang.getAchievement(this.achievementIDs[i]).n + "\n";
         i = i + 1;
      }
      return sNames;
   }
   function clone()
   {
      var oClone = new dofus.datacenter.FightChallengeData(this.id,this.showTarget,this.targetId,this.basicXpBonus,this.teamXpBonus,this.basicDropBonus,this.teamDropBonus,this.state);
      oClone.achievementIDs = this.achievementIDs;
      return oClone;
   }
}
