// Les filtres de la liste des recettes, retenus pour chaque métier le temps de la partie, comme dans Dofus Retro
// (EMU129-143)
class dofus.graphics.gapi.controls.craftviewer.RecipeFilter
{
   var craftableOnly;
   var maxLevel;
   var minLevel;
   var query;
   var slots;
   static var MAX_SLOTS = 8;
   static var MIN_LEVEL = 1;
   static var MAX_LEVEL = 200;
   static var MIN_QUERY = 2;
   static var _oByJob;
   function RecipeFilter()
   {
      this.reset();
   }
   static function of(nJobID)
   {
      if(_oByJob == undefined)
      {
         _oByJob = new Object();
      }
      if(_oByJob[nJobID] == undefined)
      {
         _oByJob[nJobID] = new dofus.graphics.gapi.controls.craftviewer.RecipeFilter();
      }
      return _oByJob[nJobID];
   }
   function reset()
   {
      this.slots = new Array();
      var i = 0;
      while(i < MAX_SLOTS)
      {
         this.slots.push(true);
         i = i + 1;
      }
      this.minLevel = MIN_LEVEL;
      this.maxLevel = MAX_LEVEL;
      this.craftableOnly = false;
      this.query = "";
   }
   // Le niveau écrit dans un champ, ou nDefault s'il est vide, ramené entre les bornes du jeu
   static function readLevel(sText, nDefault)
   {
      var nLevel = Number(sText);
      if(sText.length == 0 || _global.isNaN(nLevel))
      {
         return nDefault;
      }
      return Math.max(MIN_LEVEL,Math.min(MAX_LEVEL,nLevel));
   }
   function accepts(oCraft, oPlayer)
   {
      var nLevel = Number(oCraft.craftItem.level);
      if(nLevel < this.minLevel || nLevel > this.maxLevel || !this.slots[oCraft.itemsCount - 1])
      {
         return false;
      }
      if(!this.acceptsName(oCraft.craftItem.name))
      {
         return false;
      }
      return !this.craftableOnly || isCraftable(oCraft,oPlayer);
   }
   // Tous les mots cherchés, dans n'importe quel ordre
   function acceptsName(sName)
   {
      if(this.query.length < MIN_QUERY)
      {
         return true;
      }
      var sNormalizedName = dofus.utils.TextSearch.normalize(sName);
      var aWords = dofus.utils.TextSearch.normalize(this.query).split(" ");
      var i = 0;
      while(i < aWords.length)
      {
         if(sNormalizedName.indexOf(aWords[i]) == -1)
         {
            return false;
         }
         i = i + 1;
      }
      return true;
   }
   static function isCraftable(oCraft, oPlayer)
   {
      var i = 0;
      while(i < oCraft.items.length)
      {
         if(countInBag(oPlayer.Inventory,oCraft.items[i].unicID) < oCraft.items[i].Quantity)
         {
            return false;
         }
         i = i + 1;
      }
      return true;
   }
   static function countInBag(eaInventory, nUnicID)
   {
      var nCount = 0;
      var i = 0;
      while(i < eaInventory.length)
      {
         if(eaInventory[i].unicID == nUnicID && eaInventory[i].position == -1)
         {
            nCount += eaInventory[i].Quantity;
         }
         i = i + 1;
      }
      return nCount;
   }
   // Les recettes les plus longues d'abord, puis par type et par nom
   static function compare(oCraft1, oCraft2)
   {
      if(oCraft1.itemsCount != oCraft2.itemsCount)
      {
         return oCraft2.itemsCount - oCraft1.itemsCount;
      }
      if(oCraft1.craftItem.type != oCraft2.craftItem.type)
      {
         return oCraft2.craftItem.type - oCraft1.craftItem.type;
      }
      if(oCraft1.craftItem.name == oCraft2.craftItem.name)
      {
         return 0;
      }
      return !(oCraft1.craftItem.name < oCraft2.craftItem.name) ? 1 : -1;
   }
}
