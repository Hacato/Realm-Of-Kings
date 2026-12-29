--Psybernated Mecha Sylvia
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 Pendulum.AddProcedure(c);p.scale(c)
 p.effect(c,0,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,{id,0},CATEGORY_REMOVE|CATEGORY_DESTROY,nil,nil,nil,s.dtg,s.dop)
 p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_PIERCE)
 p.effect(c,1,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,LOCATION_HAND,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,p.ban_event,nil,p.selft,p.selfop)
 p.effect(c,2,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,nil,CATEGORY_DISABLE,EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY,nil,nil,s.ntg,s.nop)
end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(p.rmv,tp,LOCATION_MZONE,0,2,nil) and Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_MZONE,1,nil) and Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_SZONE,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_MZONE);Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,1-tp,LOCATION_ONFIELD)
end
function s.dop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectMatchingCard(tp,p.rmv,tp,LOCATION_MZONE,0,2,2,nil)
 if #g~=2 or Duel.Remove(g,POS_FACEUP,REASON_EFFECT)~=2 then return end
 if not Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_MZONE,1,nil) or not Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_SZONE,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local mg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local sg=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_SZONE,1,1,nil)
 mg:Merge(sg);Duel.Destroy(mg,REASON_EFFECT)
end
function s.nfilter(c) return c:IsFaceup() and not c:IsDisabled() end
function s.ntg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.nfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.nfilter,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE);Duel.SelectTarget(tp,s.nfilter,tp,0,LOCATION_MZONE,1,1,nil)
end
function s.nop(e,tp)
 local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local count=Duel.IsTurnPlayer(tp) and 2 or 1
 for _,code in ipairs({EFFECT_DISABLE,EFFECT_DISABLE_EFFECT}) do
  local e1=Effect.CreateEffect(e:GetHandler());e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(code);e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_SELF_TURN,count);tc:RegisterEffect(e1)
 end
end
