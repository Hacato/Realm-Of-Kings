--Psybernated Synth Katrina
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 p.contact(c,p.mon,p.mon);p.scale(c)
 p.effect(c,3,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,{id,0},CATEGORY_REMOVE,nil,nil,nil,s.rtg,s.rop)
 p.fusion_shared(c,id,0,1,4,false)
 p.effect(c,2,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,CATEGORY_REMOVE|CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET,nil,p.costone,s.btg,s.bop)
 local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_INDESTRUCTABLE_EFFECT);e:SetValue(1)
end
function s.rf(c) return p.mon(c) and c:IsAbleToRemove() end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
function s.rop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsAbleToHand() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND);local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.bop(e,tp) local c=Duel.GetFirstTarget();if c and c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT) end end
