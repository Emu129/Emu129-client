// Paquets des succès, comme dans Dofus Retro (EMU129-62)
class dofus.aks.Achievements extends dofus.aks.Handler
{
   var api;
   var aks;
   static var ALL = -1;
   function Achievements(oAKS, oAPI)
   {
      super.initialize(oAKS,oAPI);
   }
   function get manager()
   {
      return this.api.datacenter.Player.Achievements;
   }
   function claimReward(nAchievementID)
   {
      this.aks.send("jR" + nAchievementID,false);
   }
   function onPacket(sAction, sContent)
   {
      switch(sAction)
      {
         case "S":
            this.manager.score = Number(sContent);
            break;
         case "I":
            this.onList(sContent);
            break;
         case "O":
            this.onObjective(sContent);
            break;
         case "C":
            this.onFinished(sContent);
            break;
         case "R":
            this.onReward(sContent);
         default:
            return;
      }
   }
   function onList(sContent)
   {
      var aEntries = sContent.split("|");
      var i = 0;
      while(i < aEntries.length)
      {
         var aFields = aEntries[i].split(";");
         var oAchievement = this.manager.getAchievement(aFields[0]);
         if(oAchievement != undefined)
         {
            if(Number(aFields[1]) > -1)
            {
               oAchievement.finish(Number(aFields[1]));
               oAchievement.rewardsClaimed = aFields[2] == "1";
            }
            else
            {
               this.readProgress(oAchievement,aFields[3].split(","));
            }
         }
         i = i + 1;
      }
      this.manager.onRewardsChanged();
   }
   function readProgress(oAchievement, aProgress)
   {
      var i = 0;
      while(i < aProgress.length)
      {
         var aFields = aProgress[i].split(":");
         oAchievement.getObjective(Number(aFields[0])).progression = Number(aFields[1]);
         i = i + 1;
      }
   }
   function onObjective(sContent)
   {
      var aFields = sContent.split(";");
      this.manager.getAchievement(aFields[0]).getObjective(Number(aFields[1])).progression = Number(aFields[2]);
   }
   function onFinished(sContent)
   {
      var aFields = sContent.split(";");
      var oAchievement = this.manager.getAchievement(aFields[0]);
      if(oAchievement == undefined)
      {
         return undefined;
      }
      oAchievement.finish(Number(aFields[1]));
      this.manager.onFinished(oAchievement);
   }
   function onReward(sContent)
   {
      var aFields = sContent.split(";");
      this.manager.getAchievement(aFields[0]).rewardsClaimed = aFields[1] == "1";
      this.manager.onRewardsChanged();
   }
}
