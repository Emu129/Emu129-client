// Messages de combat regroupés, comme dans Dofus Retro : les effets d'un même sort sur plusieurs combattants
// tiennent en un message, au lieu d'une ligne par effet (EMU129-139)
class dofus.managers.chat.FightMessages extends dofus.utils.ApiElement
{
   var _aGroups;
   var api;
   static var PRINT_DELAY = 50;
   static var TIMER_LAYER = "fightmessages";
   static var KIND_LIFE = "LP";
   static var KIND_ACTION_POINTS = "AP";
   static var KIND_MOVEMENT_POINTS = "MP";
   static var KIND_DEATH = "DIE";
   static var KIND_EFFECT = "EFFECT";
   static var EFFECT_TYPES = [112,114,115,116,117,118,119,122,123,124,125,126,138,142,145,152,153,154,155,156,157,160,161,162,163,182,210,211,212,213,214,215,216,217,218,219,606,607,608,609,610,611];
   // Neutre, terre, feu, eau, air, plusieurs éléments à la fois : les couleurs de Dofus Retro
   static var ELEMENT_COLORS = ["7D7D7D","AB5703","FF0000","1F8EFE","4FB24F","8E1FFE"];
   static var SEVERAL_ELEMENTS = 5;
   function FightMessages(oAPI)
   {
      super();
      this.initialize(oAPI);
      this._aGroups = [];
   }
   static function getKind(nType)
   {
      switch(nType)
      {
         case 100:
         case 108:
         case 110:
            return KIND_LIFE;
         case 101:
         case 111:
         case 120:
         case 168:
            return KIND_ACTION_POINTS;
         case 78:
         case 127:
         case 128:
         case 169:
            return KIND_MOVEMENT_POINTS;
         case 103:
            return KIND_DEATH;
      }
      var _loc2_ = 0;
      while(_loc2_ < EFFECT_TYPES.length)
      {
         if(EFFECT_TYPES[_loc2_] == nType)
         {
            return KIND_EFFECT;
         }
         _loc2_ = _loc2_ + 1;
      }
      return undefined;
   }
   static function getLink(aIds, sText)
   {
      return "<a href=\'asfunction:onHref,highlightSprite," + aIds.join(",") + "\'>" + sText + "</a>";
   }
   // oEntry : id et name du combattant, puis value (points gagnés ou perdus), element, sex ou text selon le type
   function add(nType, oEntry)
   {
      var _loc4_ = nType + (oEntry.value >= 0 ? "+" : "-");
      var _loc5_;
      var _loc6_ = 0;
      while(_loc6_ < this._aGroups.length)
      {
         if(this._aGroups[_loc6_].key == _loc4_)
         {
            _loc5_ = this._aGroups[_loc6_];
         }
         _loc6_ = _loc6_ + 1;
      }
      if(_loc5_ == undefined)
      {
         _loc5_ = {key:_loc4_,kind:getKind(nType),entries:[]};
         this._aGroups.push(_loc5_);
      }
      _loc5_.entries.push(oEntry);
      ank.utils.Timer.removeTimer(this,TIMER_LAYER);
      ank.utils.Timer.setTimer(this,TIMER_LAYER,this,this.flush,PRINT_DELAY);
   }
   function flush()
   {
      ank.utils.Timer.removeTimer(this,TIMER_LAYER);
      var _loc2_ = this._aGroups;
      this._aGroups = [];
      var _loc3_ = 0;
      var _loc4_;
      while(_loc3_ < _loc2_.length)
      {
         _loc4_ = _loc2_[_loc3_].kind != KIND_LIFE ? this.getGroupText(_loc2_[_loc3_]) : this.getLifeText(_loc2_[_loc3_]);
         this.api.kernel.showMessage(undefined,_loc4_,"INFO_FIGHT_CHAT");
         _loc3_ = _loc3_ + 1;
      }
   }
   // Les entrées d'un groupe, rassemblées par combattant dans leur ordre d'arrivée
   function groupByFighter(aEntries)
   {
      var _loc3_ = [];
      var _loc4_ = {};
      var _loc5_ = 0;
      var _loc6_;
      while(_loc5_ < aEntries.length)
      {
         _loc6_ = aEntries[_loc5_];
         if(_loc4_[_loc6_.id] == undefined)
         {
            _loc4_[_loc6_.id] = {id:_loc6_.id,name:_loc6_.name,entries:[]};
            _loc3_.push(_loc4_[_loc6_.id]);
         }
         _loc4_[_loc6_.id].entries.push(_loc6_);
         _loc5_ = _loc5_ + 1;
      }
      return _loc3_;
   }
   function getColoredPoints(nPoints, nElement)
   {
      var _loc4_ = nElement != undefined ? ELEMENT_COLORS[nElement] : undefined;
      if(_loc4_ == undefined || !this.api.kernel.OptionsManager.getOption("SeeDamagesColor"))
      {
         return String(nPoints);
      }
      return "<font color=\"#" + _loc4_ + "\">" + nPoints + "</font>";
   }
   // Total d'une liste de points de vie, avec leur élément s'ils ont tous le même
   function sum(aEntries)
   {
      var _loc3_ = {total:0,element:aEntries[0].element};
      var _loc4_ = 0;
      while(_loc4_ < aEntries.length)
      {
         _loc3_.total += Math.abs(aEntries[_loc4_].value);
         if(aEntries[_loc4_].element != _loc3_.element)
         {
            _loc3_.element = SEVERAL_ELEMENTS;
         }
         _loc4_ = _loc4_ + 1;
      }
      return _loc3_;
   }
   // Une ligne par combattant, le détail des coups quand il y en a plusieurs, puis le total de tous
   function getLifeText(oGroup)
   {
      var _loc3_ = this.groupByFighter(oGroup.entries);
      var _loc4_ = [];
      var _loc5_ = 0;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      while(_loc5_ < _loc3_.length)
      {
         _loc6_ = _loc3_[_loc5_];
         _loc7_ = this.sum(_loc6_.entries);
         _loc8_ = getLink([_loc6_.id],_loc6_.name);
         if(_loc7_.total == 0)
         {
            _loc4_.push(this.api.lang.getText("NOCHANGE_LP",[_loc8_]));
         }
         else
         {
            _loc9_ = [];
            _loc10_ = 0;
            while(_loc10_ < _loc6_.entries.length)
            {
               _loc9_.push(this.getColoredPoints(Math.abs(_loc6_.entries[_loc10_].value),_loc6_.entries[_loc10_].element));
               _loc10_ = _loc10_ + 1;
            }
            _loc4_.push(this.api.lang.getText(_loc6_.entries[0].value < 0 ? "LOST_LP" : "WIN_LP",[_loc8_,this.getColoredPoints(_loc7_.total,_loc7_.element),_loc9_.length <= 1 ? "" : " (" + _loc9_.join(" + ") + ")"]));
         }
         _loc5_ = _loc5_ + 1;
      }
      var _loc11_ = this.sum(oGroup.entries);
      if(_loc3_.length > 1 && _loc11_.total > 0)
      {
         _loc4_.push(this.api.lang.getText("TOTAL_LP",[this.getColoredPoints(_loc11_.total,_loc11_.element)]));
      }
      return _loc4_.join("\n");
   }
   function getEntryText(oGroup, oEntry)
   {
      switch(oGroup.kind)
      {
         case KIND_DEATH:
            return oEntry.sex;
         case KIND_EFFECT:
            return oEntry.text;
         default:
            return String(Math.abs(oEntry.value));
      }
   }
   // Une seule ligne si chacun subit la même chose, sinon une ligne par combattant
   function getGroupText(oGroup)
   {
      var _loc3_ = this.groupByFighter(oGroup.entries);
      var _loc4_ = _loc3_.length == oGroup.entries.length;
      var _loc5_ = this.getEntryText(oGroup,oGroup.entries[0]);
      var _loc6_ = 1;
      while(_loc6_ < oGroup.entries.length)
      {
         _loc4_ = _loc4_ && this.getEntryText(oGroup,oGroup.entries[_loc6_]) == _loc5_;
         _loc6_ = _loc6_ + 1;
      }
      if(_loc4_)
      {
         return this.getLine(oGroup,this.getFighterNames(_loc3_),_loc5_);
      }
      var _loc7_ = [];
      var _loc8_ = 0;
      var _loc9_;
      var _loc10_;
      while(_loc8_ < _loc3_.length)
      {
         _loc9_ = [];
         _loc10_ = 0;
         while(_loc10_ < _loc3_[_loc8_].entries.length)
         {
            _loc9_.push(this.getEntryText(oGroup,_loc3_[_loc8_].entries[_loc10_]));
            _loc10_ = _loc10_ + 1;
         }
         _loc7_.push(this.getLine(oGroup,getLink([_loc3_[_loc8_].id],_loc3_[_loc8_].name),_loc9_.join(", ")));
         _loc8_ = _loc8_ + 1;
      }
      return _loc7_.join("\n");
   }
   function getLine(oGroup, sNames, sText)
   {
      switch(oGroup.kind)
      {
         case KIND_DEATH:
            return ank.utils.PatternDecoder.combine(this.api.lang.getText("DIE",[sNames]),sText,true);
         case KIND_EFFECT:
            return "<b>" + sNames + "</b> : " + sText;
         default:
            return this.api.lang.getText((oGroup.entries[0].value < 0 ? "LOST_" : "WIN_") + oGroup.kind,[sNames,sText]);
      }
   }
   // « Tout le monde », « Alliés » ou « Ennemis » quand l'équipe entière est touchée, sinon les noms
   function getFighterNames(aFighters)
   {
      if(aFighters.length == 1)
      {
         return getLink([aFighters[0].id],aFighters[0].name);
      }
      var _loc3_ = {};
      var _loc4_ = 0;
      while(_loc4_ < aFighters.length)
      {
         _loc3_[aFighters[_loc4_].id] = true;
         _loc4_ = _loc4_ + 1;
      }
      var _loc5_ = [{size:0,complete:true,ids:{}},{size:0,complete:true,ids:{}}];
      var _loc6_ = this.api.datacenter.Sprites.getItems();
      var _loc7_;
      var _loc8_;
      for(var k in _loc6_)
      {
         _loc7_ = _loc6_[k];
         _loc8_ = _loc5_[_loc7_.Team];
         if(!(_loc8_ == undefined || _loc7_.isClear && !_loc3_[_loc7_.id]))
         {
            _loc8_.size = _loc8_.size + 1;
            _loc8_.ids[_loc7_.id] = true;
            _loc8_.complete = _loc8_.complete && _loc3_[_loc7_.id] == true;
         }
      }
      if(_loc5_[0].size > 0 && (_loc5_[0].complete && (_loc5_[1].size > 0 && _loc5_[1].complete)))
      {
         return this.api.lang.getText("EVERYONE");
      }
      var _loc9_ = [];
      var _loc10_ = {};
      var _loc11_ = this.api.datacenter.Player.data.Team;
      _loc4_ = 0;
      while(_loc4_ < _loc5_.length)
      {
         if(_loc11_ != undefined && (_loc5_[_loc4_].complete && _loc5_[_loc4_].size > 1))
         {
            _loc9_.push(this.api.lang.getText(_loc4_ != _loc11_ ? "ENEMIES" : "ALLIES"));
            for(var k in _loc5_[_loc4_].ids)
            {
               _loc10_[k] = true;
            }
         }
         _loc4_ = _loc4_ + 1;
      }
      _loc4_ = 0;
      while(_loc4_ < aFighters.length)
      {
         if(!_loc10_[aFighters[_loc4_].id])
         {
            _loc9_.push(getLink([aFighters[_loc4_].id],aFighters[_loc4_].name));
         }
         _loc4_ = _loc4_ + 1;
      }
      return _loc9_.join(", ");
   }
}
