// Conditions d'un objet en toutes lettres, avec les conditions que Dofus Retro sait nommer en plus de celles de 1.29 :
// quêtes, étapes, objectifs, objet équipé, maison, zone, région (EMU129-140).
class dofus.utils.ConditionText
{
   static var OPERATORS = [">","<","=","!","E","X","~","%"];
   // Place du nom de chaque condition dans le texte ITEM_CHARACTERISTICS
   static var NAMES = ["CS","Cs","CV","Cv","CA","Ca","CI","Ci","CW","Cw","CC","Cc","","PG","PJ","Pj","PM","PA","PN","PE","","PS","PR","PL","PK","Pg","Pr","Ps","Pa","PP","PZ","CM"];
   // Conditions qui ne concernent que l'équipe du jeu
   static var STAFF_CODES = {PZ:true,PX:true,Sc:true};
   static function describe(sConditions)
   {
      var oApi = _global.API;
      if(sConditions == undefined || sConditions.length == 0)
      {
         return [String(oApi.lang.getText("NO_CONDITIONS"))];
      }
      var aTexts = [];
      var aGroups = sConditions.split("(").join("").split(")").join("").split("&");
      var i = 0;
      while(i < aGroups.length)
      {
         var aChoices = aGroups[i].split("|");
         var j = 0;
         while(j < aChoices.length)
         {
            var oCondition = parse(aChoices[j]);
            if(oCondition != undefined)
            {
               if(STAFF_CODES[oCondition.code] && !oApi.datacenter.Player.isAuthorized)
               {
                  break;
               }
               if(oCondition.code != "PM")
               {
                  var sLink = j > 0 ? oApi.lang.getText("ITEM_OR") + " " : (i > 0 && aTexts.length > 0 ? oApi.lang.getText("AND") + " " : "");
                  aTexts.push(sLink + getText(oCondition));
               }
            }
            j = j + 1;
         }
         i = i + 1;
      }
      return aTexts;
   }
   // Une condition tient en un code de deux lettres, un opérateur et une valeur
   static function parse(sCondition)
   {
      var sOperator = sCondition.charAt(2);
      var i = 0;
      while(i < OPERATORS.length)
      {
         if(OPERATORS[i] == sOperator)
         {
            return {code:sCondition.substr(0,2),operator:sOperator,value:sCondition.substr(3)};
         }
         i = i + 1;
      }
      return undefined;
   }
   static function getText(oCondition)
   {
      var oLang = _global.API.lang;
      var sValue = getValue(oCondition.code,oCondition.value);
      var sKey;
      switch(oCondition.code)
      {
         case "BI":
            return oLang.getText("UNUSABLE");
         case "CO":
            return sValue;
         case "Qa":
            sKey = oCondition.operator == "=" ? "QUEST_X_IN_PROGRESS" : "QUEST_X_NOT_IN_PROGRESS";
            break;
         case "Qf":
            sKey = oCondition.operator == "=" ? "QUEST_X_DONE" : "QUEST_X_NOT_DONE";
            break;
         case "Qs":
            sKey = {eq:"STEP_X_IN_PROGRESS",ne:"STEP_X_NOT_IN_PROGRESS",gt:"STEP_X_DONE",lt:"STEP_X_NOT_DONE"}[getOperatorName(oCondition.operator)];
            break;
         case "Qo":
            sKey = oCondition.operator == ">" ? "OBJECTIVE_X_DONE" : "OBJECTIVE_X_NOT_DONE";
            break;
         case "PO":
            sKey = {eq:"ITEM_DO_POSSESS",ne:"ITEM_DO_NOT_POSSESS",on:"ITEM_EQUIPPED",off:"ITEM_NOT_EQUIPPED"}[getOperatorName(oCondition.operator)];
      }
      if(sKey != undefined)
      {
         return oLang.getText(sKey,[sValue]);
      }
      return getName(oCondition.code) + " " + (oCondition.operator == "!" ? oLang.getText("ITEM_NO") : oCondition.operator) + " " + sValue;
   }
   static function getOperatorName(sOperator)
   {
      switch(sOperator)
      {
         case "=":
            return "eq";
         case "!":
            return "ne";
         case ">":
            return "gt";
         case "<":
            return "lt";
         case "E":
            return "on";
         case "X":
            return "off";
         default:
            return "";
      }
   }
   static function getName(sCode)
   {
      var oLang = _global.API.lang;
      switch(sCode)
      {
         case "PB":
            return oLang.getText("SUBAREA");
         case "Po":
            return oLang.getText("AREA");
      }
      var i = 0;
      while(i < NAMES.length)
      {
         if(NAMES[i] == sCode)
         {
            return oLang.getText("ITEM_CHARACTERISTICS").split(",")[i];
         }
         i = i + 1;
      }
      return sCode;
   }
   static function getValue(sCode, sValue)
   {
      var oLang = _global.API.lang;
      var aParts = sValue.split(",");
      switch(sCode)
      {
         case "Ps":
            return oLang.getAlignment(Number(sValue)).n;
         case "PS":
            return oLang.getText(sValue != "1" ? "MALE" : "FEMELE");
         case "PB":
            return getPlaceName(oLang.getMapSubAreaText(Number(sValue)).n);
         case "Po":
            return getPlaceName(oLang.getMapAreaText(Number(sValue)).n);
         case "Pr":
            return oLang.getAlignmentSpecialization(Number(sValue)).n;
         case "Pg":
            return oLang.getAlignmentFeat(Number(aParts[0])).n + (aParts.length != 2 ? "" : " (" + Number(aParts[1]) + ")");
         case "PG":
            return oLang.getClassText(Number(sValue)).sn;
         case "PJ":
         case "Pj":
            return oLang.getJobText(aParts[0]).n + (aParts[1] == undefined ? "" : " (" + oLang.getText("LEVEL_SMALL") + " " + aParts[1] + ")");
         case "PO":
            return oLang.getItemUnicText(Number(sValue)).n;
         case "CO":
            return oLang.getText(sValue != "1" ? "DO_NOT_OWN_HOUSE" : "OWN_HOUSE");
         case "Qa":
         case "Qf":
            return oLang.getQuestText(Number(sValue));
         case "Qs":
            return oLang.getQuestStepText(Number(sValue)).n;
         case "Qo":
            return oLang.getQuestObjectiveTypeText(Number(sValue));
         default:
            return sValue;
      }
   }
   // Les sous-zones sans nom affiché commencent par deux barres
   static function getPlaceName(sName)
   {
      return sName.substr(0,2) != "//" ? sName : sName.substr(2);
   }
}
