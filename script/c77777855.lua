--Mystic Fauna Deergle
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.xyz(c,m.mon)
 local f=function(c) return c:IsSetCard(m.SET) and c:IsSpellTrap() end
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,1,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY,nil,function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) and e:GetHandler():GetMaterial():IsExists(Card.IsType,1,nil,TYPE_SYNCHRO) end,nil,m.thtg(LOCATION_DECK,f),function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,function(c) return f(c) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g);m.apply(e,tp,EFFECT_IMMUNE_EFFECT,LOCATION_ONFIELD,0,function(e,c) return c:IsFaceup() and c:IsSetCard(m.SET) end,m.immune,RESET_PHASE|PHASE_END) end
 end)
 m.reg(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,0,nil,nil,nil,nil,m.detach,nil,m.deergle)
end
s.listed_series={0x40a}
