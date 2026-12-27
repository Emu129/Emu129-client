// Pose d'un coup les ingrédients d'une recette choisie dans la liste, comme dans Dofus Retro (EMU129-143) : un objet
// marqué en favori n'est jamais pris.
class dofus.graphics.gapi.ui.craft.RecipePlacer
{
   function RecipePlacer()
   {
   }
   static function place(oApi, nSkillID, nTargetItemID, eaBag, eaPlaced)
   {
      if(!isRecipeOfSkill(oApi,nSkillID,nTargetItemID))
      {
         return undefined;
      }
      var aRecipe = oApi.lang.getCraftText(nTargetItemID);
      var aMovements = new Array();
      var i = 0;
      while(i < eaPlaced.length)
      {
         aMovements.push({Add:false,ID:eaPlaced[i].ID,Quantity:eaPlaced[i].Quantity});
         i = i + 1;
      }
      var j = 0;
      while(j < aRecipe.length)
      {
         var oFound = findIngredient(eaBag,eaPlaced,aRecipe[j][0],aRecipe[j][1]);
         if(oFound.item == undefined)
         {
            if(oFound.isLocked)
            {
               oApi.kernel.showMessage(undefined,oApi.lang.getText("ERROR_291"),"ERROR_CHAT");
            }
            oApi.kernel.showMessage(undefined,oApi.lang.getText("DONT_HAVE_ALL_INGREDIENT"),"ERROR_BOX");
            return undefined;
         }
         aMovements.push({Add:true,ID:oFound.item.ID,Quantity:aRecipe[j][1]});
         j = j + 1;
      }
      oApi.network.Exchange.movementItems(aMovements);
   }
   static function isRecipeOfSkill(oApi, nSkillID, nTargetItemID)
   {
      var aRecipes = oApi.lang.getSkillText(nSkillID).cl;
      var i = 0;
      while(i < aRecipes.length)
      {
         if(aRecipes[i] == nTargetItemID)
         {
            return true;
         }
         i = i + 1;
      }
      return false;
   }
   // Ce qui est déjà posé revient d'abord dans le sac : il compte donc aussi
   static function findIngredient(eaBag, eaPlaced, nUnicID, nQuantity)
   {
      var bLocked = false;
      var i = 0;
      while(i < eaBag.length)
      {
         var oItem = eaBag[i];
         if(oItem.unicID == nUnicID && oItem.position == -1)
         {
            if(oItem.isLock)
            {
               bLocked = true;
            }
            else if(!(oItem.Quantity + placedQuantity(eaPlaced,oItem.ID) < nQuantity))
            {
               return {item:oItem,isLocked:false};
            }
         }
         i = i + 1;
      }
      var j = 0;
      while(j < eaPlaced.length)
      {
         if(eaPlaced[j].unicID == nUnicID && !(eaPlaced[j].Quantity < nQuantity))
         {
            return {item:eaPlaced[j],isLocked:false};
         }
         j = j + 1;
      }
      return {item:undefined,isLocked:bLocked};
   }
   static function placedQuantity(eaPlaced, nItemID)
   {
      var oFound = eaPlaced.findFirstItem("ID",nItemID);
      return oFound.index == -1 ? 0 : Number(oFound.item.Quantity);
   }
}
