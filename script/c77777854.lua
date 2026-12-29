--Mystic Fauna Hummingbird
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.syn(c,nil)
 m.field(c,EFFECT_UPDATE_ATTACK,LOCATION_MZONE,LOCATION_MZONE,0,aux.TargetBoolFunction(Card.IsRace,RACE_BEAST),function(e,c) local tp=e:GetHandlerPlayer();return 100*Duel.GetMatchingGroupCount(function(c) return m.mon(c) and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) end,tp,LOCATION_GRAVE|LOCATION_MZONE,0,nil) end)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_ATTACK_ANNOUNCE,LOCATION_MZONE,0,CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON,nil,nil,function(e,tp) return Duel.GetAttackTarget()==e:GetHandler() end,nil,s.tg,s.op)
 m.reg(c,EFFECT_TYPE_QUICK_O,EVENT_BECOME_TARGET,LOCATION_MZONE,0,CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON,nil,nil,function(e,tp,eg) return eg:IsContains(e:GetHandler()) end,nil,s.tg,s.op)
end
s.listed_series={0x40a}
function s.ts(c,e,tp) return m.spfilter(c,e,tp,m.mon) and c:IsType(TYPE_TUNER) end
function s.ns(c,e,tp) return m.spfilter(c,e,tp,m.mon) and not c:IsType(TYPE_TUNER) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToDeck() and Duel.GetMZoneCount(tp,c)>1 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.IsExistingMatchingCard(s.ts,tp,LOCATION_DECK,0,1,nil,e,tp) and Duel.IsExistingMatchingCard(s.ns,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 if not Duel.IsExistingMatchingCard(s.ts,tp,LOCATION_DECK,0,1,nil,e,tp) or not Duel.IsExistingMatchingCard(s.ns,tp,LOCATION_DECK,0,1,nil,e,tp) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,s.ts,tp,LOCATION_DECK,0,1,1,nil,e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);g:Merge(Duel.SelectMatchingCard(tp,s.ns,tp,LOCATION_DECK,0,1,1,nil,e,tp))
 if #g==2 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
