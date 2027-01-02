--Mystic Fauna Vinoceros
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.syn(c,m.mon)
 local f=function(c) return m.mon(c) and not c:IsType(TYPE_SYNCHRO|TYPE_XYZ) end
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,{1,id},m.syncon,nil,m.sptg(LOCATION_GRAVE,f),m.spop(LOCATION_GRAVE,f))
 m.reg(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,CATEGORY_TODECK,nil,1,nil,nil,s.tdtg,s.tdop)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_ATTACK_ANNOUNCE,LOCATION_MZONE,2,nil,nil,nil,s.atcon,nil,s.attg,s.atop)
end
s.listed_series={0x40a}
function s.f(c) return m.mon(c) and c:IsAbleToDeck() end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.f),tp,LOCATION_GRAVE,0,1,nil) end;Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE) end
function s.tdop(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.f),tp,LOCATION_GRAVE,0,1,1,nil);if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end end
function s.atcon(e,tp) return Duel.GetAttacker():IsControler(1-tp) end
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsCanBeBattleTarget,tp,LOCATION_MZONE,0,1,Duel.GetAttackTarget(),Duel.GetAttacker()) end end
function s.atop(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACKTARGET);local g=Duel.SelectMatchingCard(tp,Card.IsCanBeBattleTarget,tp,LOCATION_MZONE,0,1,1,Duel.GetAttackTarget(),Duel.GetAttacker());if #g>0 then Duel.ChangeAttackTarget(g:GetFirst()) end end
