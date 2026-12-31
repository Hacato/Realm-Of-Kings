local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,"double",false,false,false,nil,EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp) return ep==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellEffect() end)
 W.rankspellproc(c,id,"double",false,false,false,nil,EVENT_SPSUMMON_SUCCESS,function(e,tp,eg) return eg:IsExists(function(tc) return tc:IsSummonPlayer(1-tp) and tc:IsSummonType(SUMMON_TYPE_XYZ) end,1,nil) end)
end
