--Fancy HERO Aquamarie — verified original wiki card
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_TO_HAND)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:IsPreviousLocation(LOCATION_DECK) and c:IsReason(REASON_EFFECT)
  and re and not re:GetHandler():IsCode(id)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
  Duel.BreakEffect()
  Duel.Draw(tp,2,REASON_EFFECT)
 end
end
