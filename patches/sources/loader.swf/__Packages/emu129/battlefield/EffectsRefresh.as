/**
 * Liste des effets d'un combattant remise à jour par le serveur, sans désenvoûtement (EMU129-402).
 *
 * Le client ne sait pas retirer un seul effet. Le serveur Emu129 envoie donc « GA;132 » d'un combattant à lui-même, puis
 * les effets qui restent : le chat n'a pas à annoncer que ses envoûtements sont enlevés.
 */
class emu129.battlefield.EffectsRefresh
{
   static var REMOVE_ALL_EFFECTS = "132";
   static function isRefresh(sAction)
   {
      var _loc2_ = sAction.split(";");
      return _loc2_[1] == emu129.battlefield.EffectsRefresh.REMOVE_ALL_EFFECTS && _loc2_[2] == _loc2_[3];
   }
   static function play(api, sAction)
   {
      // core.swf redéfinit onActions : il joue l'action, et le message qu'il donne au chat est ignoré
      api.kernel.showMessage = function()
      {
      };
      api.network.GameActions.onActions(sAction);
      delete api.kernel.showMessage;
   }
}
