--Lala the Lil Dullahan
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
end
function s.xyzfilter(c)
 return c:IsType(TYPE_XYZ) and c:IsRace(RACE_ZOMBIE) and c:IsXyzSummonable()
end
function s.potential(c,e,tp,tc)
 if not c:IsType(TYPE_XYZ) or not c:IsRace(RACE_ZOMBIE) then return false end
 if c:IsXyzSummonable() then return true end
 return c:IsRank(1) and tc:IsCanBeXyzMaterial(c,tp,REASON_EFFECT)
  and Duel.IsExistingMatchingCard(function(mc) return mc:IsFaceup() and mc:IsLevel(1) and mc:IsCanBeXyzMaterial(c,tp) end,tp,LOCATION_MZONE,0,1,nil)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function s.filter(c,e,tp)
 return c:IsType(TYPE_EFFECT) and c:HasLevel() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
  and Duel.IsExistingMatchingCard(s.potential,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and chkc:IsControler(tp) and s.filter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 tc:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_CHANGE_LEVEL)
 e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e3:SetValue(1)
 e3:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e3)
 Duel.SpecialSummonComplete()
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local xc=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
 if xc then Duel.XyzSummon(tp,xc) end
end
