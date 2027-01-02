--Transcending Kosmos
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_CHAINING)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={800000392}
function s.mon(c,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsChainDisablable(ev) then return false end
 local ex,g,n,p,loc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
 if not ex then return false end
 if g then return n+g:FilterCount(s.mon,nil,tp)-#g>0 end
 return p==tp and loc and (loc&LOCATION_MZONE)~=0 and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>0
end
function s.filter(c,e,tp) return c:IsCode(800000392) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
 if re:GetHandler():IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0) end
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.NegateEffect(ev) then return end
 local tc=re:GetHandler()
 if tc:IsRelateToEffect(re) and Duel.Destroy(tc,REASON_EFFECT)>0 and Duel.GetLocationCountFromEx(tp,tp,nil)>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
  Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
 end
end
