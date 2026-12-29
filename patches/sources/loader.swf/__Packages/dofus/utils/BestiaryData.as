// Monstres qu'on peut rencontrer : grades, sorts, butins et lieux (EMU129-147). Le serveur écrit le fichier lang
// « bestiary » depuis ses propres tables, celles des combats.
class dofus.utils.BestiaryData
{
   static var _oGrades = {};
   static var _oDrops = {};
   // Vrai si ce serveur de jeu fait aussi tomber les équipements (EMU129-318) : le fichier lang, commun à tous les
   // serveurs, garde ces butins à part (e et BSE)
   static var _bAllItemDrops = false;
   // Annoncé à chaque entrée en jeu : le joueur peut avoir changé de serveur
   static function showAllItemDrops(bAllItemDrops)
   {
      if(bAllItemDrops == _bAllItemDrops)
      {
         return undefined;
      }
      _bAllItemDrops = bAllItemDrops;
      _oDrops = {};
      dofus.graphics.gapi.controls.encyclopedia.ItemsTab.forgetEntries();
   }
   static function getMonsters()
   {
      return _global.API.lang.getValueFromSOXtra("BST");
   }
   static function exists(nMonsterID)
   {
      return getMonsters()[nMonsterID] != undefined;
   }
   static function split(sList)
   {
      return sList == undefined || sList == "" ? [] : sList.split(",");
   }
   static function splitNumbers(sList)
   {
      var aTexts = split(sList);
      var aNumbers = [];
      var i = 0;
      while(i < aTexts.length)
      {
         aNumbers.push(Number(aTexts[i]));
         i = i + 1;
      }
      return aNumbers;
   }
   // Grades du monstre, du plus petit au plus grand
   static function getGrades(nMonsterID)
   {
      if(_oGrades[nMonsterID] == undefined)
      {
         var aGrades = [];
         var nGrade = 1;
         while(nGrade <= 10)
         {
            var sGrade = getMonsters()[nMonsterID]["g" + nGrade];
            if(sGrade != undefined)
            {
               var aValues = splitNumbers(sGrade);
               aGrades.push({grade:nGrade,level:aValues[0],life:aValues[1],actionPoints:aValues[2],movementPoints:aValues[3],initiative:aValues[4],resistances:aValues.slice(5),key:sGrade + "|" + getMonsters()[nMonsterID]["s" + nGrade]});
            }
            nGrade = nGrade + 1;
         }
         _oGrades[nMonsterID] = aGrades;
      }
      return _oGrades[nMonsterID];
   }
   static function getSpells(nMonsterID, nGrade)
   {
      var aTexts = split(getMonsters()[nMonsterID]["s" + nGrade]);
      var aSpells = [];
      var i = 0;
      while(i < aTexts.length)
      {
         var aSpell = splitNumbers(aTexts[i].split(":").join(","));
         aSpells.push(new dofus.datacenter.Spell(aSpell[0],aSpell[1]));
         i = i + 1;
      }
      return aSpells;
   }
   // Butins du monstre, du plus fréquent au plus rare
   static function getDrops(nMonsterID)
   {
      if(_oDrops[nMonsterID] == undefined)
      {
         var aDrops = readDrops(getMonsters()[nMonsterID].d,false);
         if(_bAllItemDrops)
         {
            aDrops = aDrops.concat(readDrops(getMonsters()[nMonsterID].e,true));
         }
         aDrops.sort(compareRates);
         _oDrops[nMonsterID] = aDrops;
      }
      return _oDrops[nMonsterID];
   }
   static function readDrops(sList, bAdded)
   {
      var aTexts = split(sList);
      var aDrops = [];
      var i = 0;
      while(i < aTexts.length)
      {
         var aDrop = splitNumbers(aTexts[i].split(":").join(","));
         aDrops.push(new dofus.datacenter.ItemDrop(aDrop[0],aDrop[1],aDrop[2],aDrop[3],bAdded));
         i = i + 1;
      }
      return aDrops;
   }
   static function compareRates(oFirst, oSecond)
   {
      return oSecond.rate != oFirst.rate ? oSecond.rate - oFirst.rate : oFirst.unicID - oSecond.unicID;
   }
   // Monstres qui laissent cet objet
   static function getOwners(nItemID)
   {
      var aOwners = splitNumbers(_global.API.lang.getValueFromSOXtra("BSD")[nItemID]);
      return !_bAllItemDrops ? aOwners : aOwners.concat(splitNumbers(_global.API.lang.getValueFromSOXtra("BSE")[nItemID]));
   }
   static function isDropped(nItemID)
   {
      return _global.API.lang.getValueFromSOXtra("BSD")[nItemID] != undefined || _bAllItemDrops && _global.API.lang.getValueFromSOXtra("BSE")[nItemID] != undefined;
   }
   // Cartes des groupes qui restent sur place
   static function getFixedMaps(nMonsterID)
   {
      return splitNumbers(getMonsters()[nMonsterID].m);
   }
   static function getSpawnSubareas(nMonsterID)
   {
      return splitNumbers(getMonsters()[nMonsterID].a);
   }
   // Territoires du monstre, ceux des groupes fixes compris
   static function getSubareas(nMonsterID)
   {
      var aSubareas = getSpawnSubareas(nMonsterID);
      var oKnown = {};
      var i = 0;
      while(i < aSubareas.length)
      {
         oKnown[aSubareas[i]] = true;
         i = i + 1;
      }
      var aMaps = getFixedMaps(nMonsterID);
      i = 0;
      while(i < aMaps.length)
      {
         var nSubarea = Number(_global.API.lang.getMapText(aMaps[i]).sa);
         if(!_global.isNaN(nSubarea) && oKnown[nSubarea] == undefined)
         {
            oKnown[nSubarea] = true;
            aSubareas.push(nSubarea);
         }
         i = i + 1;
      }
      return aSubareas;
   }
}
