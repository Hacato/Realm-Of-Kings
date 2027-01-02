--Fancy HERO Starla
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.filter(c,e,tp,lv)
 return c:HasLevel() and c:IsLevel(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.tfilter(c,e,tp,slv)
 if not c:IsFaceup() or not c:HasLevel() then return false end
 local lv=math.abs(c:GetLevel()-slv)
 return lv>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp,lv)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local slv=e:GetHandler():GetLevel()
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tfilter(chkc,e,tp,slv) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.tfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e,tp,slv) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.tfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e,tp,slv)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 local c=e:GetHandler();local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:HasLevel() or not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:HasLevel() or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local lv=math.abs(c:GetLevel()-tc:GetLevel())
 if lv==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,lv)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
