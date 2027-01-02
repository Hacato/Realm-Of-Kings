--Shining Butterfly
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_RECOVER)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetTarget(s.rectg)
 e:SetOperation(s.recop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EVENT_CHAINING)
 e2:SetCondition(s.negcon)
 e2:SetCost(Cost.SelfTribute)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 e3:SetRange(LOCATION_GRAVE)
 e3:SetCode(EVENT_PHASE|PHASE_END)
 e3:SetCountLimit(1)
 e3:SetCondition(function(e) return e:GetHandler():GetFlagEffect(id)>0 end)
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)
 if chk==0 then return n>0 end
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,n*500)
end
function s.recop(e,tp)
 Duel.Recover(tp,Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)*500,REASON_EFFECT)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsChainNegatable(ev) or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return g and g:IsExists(function(c) return c:IsOnField() and c:IsControler(tp) end,1,nil)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.NegateActivation(ev) then return end
 local tc=re:GetHandler()
 if not tc:IsRelateToEffect(re) or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
 Duel.BreakEffect()
 if re:IsActiveType(TYPE_SPELL) then
  Duel.Draw(tp,1,REASON_EFFECT)
 elseif re:IsActiveType(TYPE_TRAP) then
  local hg=Duel.GetMatchingGroup(Card.IsAbleToGrave,1-tp,LOCATION_HAND,0,nil)
  if #hg>0 then
   Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)
   Duel.SendtoGrave(hg:Select(1-tp,1,1,nil),REASON_EFFECT)
  end
 elseif re:IsActiveType(TYPE_MONSTER) then
  local c=e:GetHandler()
  if c:IsLocation(LOCATION_GRAVE) then c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end
 end
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
 e:GetHandler():ResetFlagEffect(id)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
