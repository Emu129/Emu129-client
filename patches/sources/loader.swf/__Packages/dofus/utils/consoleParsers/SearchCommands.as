// Commandes de recherche de la console, comme dans Dofus Retro : elles donnent le numéro d'un élément du jeu d'après
// un morceau de son nom, à partir des fichiers lang (EMU129-139)
class dofus.utils.consoleParsers.SearchCommands
{
   static var MAX_RESULTS = 200;
   // section du fichier lang, liste dans cette section, champ du nom
   static var COMMANDS = {SEARCHITEM:{section:"I",list:"u",name:"n"},SEARCHMONSTER:{section:"M",name:"n"},SEARCHSPELL:{section:"S",name:"n"},SEARCHJOB:{section:"J",name:"n"},SEARCHNPC:{section:"N",list:"d",name:"n"},SEARCHQUEST:{section:"Q",list:"q"},SEARCHSUBAREA:{section:"MA",list:"sa",name:"n"},SEARCHTITLE:{section:"PT",name:"t"},SEARCHBREED:{section:"G",name:"sn"}};
   function SearchCommands()
   {
   }
   static function getNames()
   {
      var _loc2_ = [];
      for(var k in COMMANDS)
      {
         _loc2_.push(k);
      }
      _loc2_.sort();
      return _loc2_;
   }
   static function isCommand(sCommand)
   {
      return COMMANDS[sCommand] != undefined;
   }
   static function search(oApi, sCommand, sText)
   {
      if(sText.length < 2)
      {
         return "Usage : /" + sCommand + " &lt;morceau du nom, deux lettres au moins&gt;";
      }
      var _loc5_ = COMMANDS[sCommand];
      var _loc6_ = oApi.lang.getValueFromSOXtra(_loc5_.section);
      if(_loc5_.list != undefined)
      {
         _loc6_ = _loc6_[_loc5_.list];
      }
      var _loc7_ = [];
      var _loc8_;
      for(var k in _loc6_)
      {
         _loc8_ = String(_loc5_.name != undefined ? _loc6_[k][_loc5_.name] : _loc6_[k]);
         if(_loc8_.toUpperCase().indexOf(sText.toUpperCase()) != -1)
         {
            _loc7_.push({id:Number(k),name:_loc8_});
         }
      }
      _loc7_.sortOn("id",Array.NUMERIC);
      var _loc9_ = _loc7_.length + " résultat(s) pour \"" + sText + "\"";
      var _loc10_ = 0;
      while(_loc10_ < _loc7_.length && _loc10_ < MAX_RESULTS)
      {
         _loc9_ += "\n " + _loc7_[_loc10_].name + " : " + _loc7_[_loc10_].id;
         _loc10_ = _loc10_ + 1;
      }
      if(_loc7_.length > MAX_RESULTS)
      {
         _loc9_ += "\n (les " + MAX_RESULTS + " premiers)";
      }
      return _loc9_;
   }
}
