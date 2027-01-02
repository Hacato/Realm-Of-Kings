local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET};s.listed_names={2009000024}
function s.initial_effect(c)
 B.ritbase(c);B.reveal_search(c,id,2009000024)
 B.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk) local n=Duel.GetMatchingGroupCount(Card.IsRace,tp,LOCATION_GRAVE,0,nil,RACE_PLANT)*200;if chk==0 then return n>0 end;Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,n) end,function(e,tp) Duel.Damage(1-tp,Duel.GetMatchingGroupCount(Card.IsRace,tp,LOCATION_GRAVE,0,nil,RACE_PLANT)*200,REASON_EFFECT) end,B.plantsent,nil,CATEGORY_DAMAGE,EFFECT_FLAG_DELAY)
 B.negate(c,id,2,function(e,tp,eg,ep,ev,re) return re:IsHasCategory(CATEGORY_SPECIAL_SUMMON) end,nil,true,false)
end
