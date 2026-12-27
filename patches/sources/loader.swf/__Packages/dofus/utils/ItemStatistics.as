// Fourchettes d'effets des modèles d'objets et bonus de panoplie (EMU129-135) : fichier lang « itemstats », que le
// serveur écrit depuis ses propres données.
class dofus.utils.ItemStatistics
{
   // Effets possibles d'un modèle, au même format que ceux d'un objet possédé
   static function getBaseEffects(nItemID)
   {
      return parse(_global.API.lang.getValueFromSOXtra("ISTA")[nItemID]);
   }
   // Texte des bonus d'une panoplie quand on en porte nCount objets
   static function getSetBonus(nSetID, nCount)
   {
      var sBonus = _global.API.lang.getValueFromSOXtra("ISTB")[nSetID]["e" + nCount];
      return sBonus == undefined ? "" : sBonus;
   }
   static function parse(sEffects)
   {
      var aEffects = [];
      if(sEffects == undefined || sEffects == "")
      {
         return aEffects;
      }
      var aTexts = sEffects.split(",");
      var i = 0;
      while(i < aTexts.length)
      {
         var aEffect = aTexts[i].split("#");
         aEffect[0] = _global.parseInt(aEffect[0],16);
         var j = 1;
         while(j <= 3)
         {
            aEffect[j] = aEffect[j] == "0" ? undefined : _global.parseInt(aEffect[j],16);
            j = j + 1;
         }
         aEffects.push(aEffect);
         i = i + 1;
      }
      return aEffects;
   }
   // Compare un effet à la fourchette de son modèle : isOver s'il la dépasse, isExo si le modèle ne l'a pas.
   // aBase est vidé au fil des appels, pour qu'une ligne en double soit comparée à la suivante.
   static function compare(oEffect, aBase)
   {
      var i = 0;
      while(i < aBase.length)
      {
         var aRange = aBase[i];
         if(aRange[0] == oEffect.type)
         {
            aBase.splice(i,1);
            var nMax = aRange[2] == undefined ? aRange[1] : aRange[2];
            oEffect.isOver = oEffect.operator == "+" && oEffect.param1 > nMax || oEffect.operator == "-" && oEffect.param1 < aRange[1];
            oEffect.isExo = false;
            return undefined;
         }
         i = i + 1;
      }
      oEffect.isOver = false;
      oEffect.isExo = oEffect.operator == "+" || oEffect.operator == "-";
   }
}
