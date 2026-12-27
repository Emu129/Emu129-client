// Filtres des objets de Dofus Retro (EMU129-135), les mêmes dans l'inventaire, les coffres, les échanges et les étals.
// Chaque objet est dans une seule catégorie ; « favoris » et « tout » en traversent plusieurs.
class dofus.graphics.gapi.controls.inventory.ItemFilter
{
   static var EQUIPMENT = "equipement";
   static var CONSUMABLES = "nonequipement";
   static var RESOURCES = "resources";
   static var ALL = "all";
   static var SOULS = "soul";
   static var RUNES = "runes";
   static var CEREMONIALS = "ceremonial";
   static var FAVORITES = "favorites";
   static var QUEST = "quest";
   static var SUPERTYPE_CONSUMABLE = 6;
   static var SUPERTYPE_CAPTURE = 8;
   static var SUPERTYPE_RESOURCE = 9;
   static var SUPERTYPE_QUEST = 14;
   static var TYPE_RUNE = 78;
   static var TYPE_FULL_SOUL_STONE = 85;
   // Grandes familles qui se portent
   static var WORN_SUPERTYPES = [false,true,true,true,true,true,false,true,false,false,true,true,true,true];
   static function isEquipment(oItem)
   {
      return WORN_SUPERTYPES[oItem.superType] == true;
   }
   static function isSoulStone(oItem)
   {
      return oItem.superType == SUPERTYPE_CAPTURE || oItem.type == TYPE_FULL_SOUL_STONE;
   }
   static function getCategory(oItem)
   {
      if(oItem.isCeremonial)
      {
         return CEREMONIALS;
      }
      if(oItem.type == TYPE_RUNE)
      {
         return RUNES;
      }
      if(isSoulStone(oItem))
      {
         return SOULS;
      }
      if(isEquipment(oItem))
      {
         return EQUIPMENT;
      }
      switch(oItem.superType)
      {
         case SUPERTYPE_CONSUMABLE:
            return CONSUMABLES;
         case SUPERTYPE_RESOURCE:
            return RESOURCES;
         case SUPERTYPE_QUEST:
            return QUEST;
         default:
            return undefined;
      }
   }
   static function accepts(sFilter, oItem)
   {
      switch(sFilter)
      {
         case FAVORITES:
            return oItem.isLock == true;
         case ALL:
            return oItem.superType < SUPERTYPE_QUEST;
         default:
            return sFilter != undefined && getCategory(oItem) == sFilter;
      }
   }
   static function getLabel(oApi, sFilter)
   {
      switch(sFilter)
      {
         case CONSUMABLES:
            return oApi.lang.getText("CONSUMABLES");
         case RESOURCES:
            return oApi.lang.getText("RESSOURECES");
         case ALL:
            return oApi.lang.getText("ALL");
         case SOULS:
            return oApi.lang.getText("SOUL");
         case RUNES:
            return oApi.lang.getText("RUNES");
         case CEREMONIALS:
            return oApi.lang.getText("ITEM_TYPE_CEREMONIAL");
         case FAVORITES:
            return oApi.lang.getText("FAVORITE_TYPE");
         case QUEST:
            return oApi.lang.getText("QUEST_OBJECTS");
         default:
            return oApi.lang.getText("EQUIPEMENT");
      }
   }
}
