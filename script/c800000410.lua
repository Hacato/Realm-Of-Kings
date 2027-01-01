--Aurelius Change
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={0x9008}
s.listed_names={800000383,800000389,800000379,800000388,800000384,800000385,800000390,800000387,800000386,800000408,800000409,800000430,800000448,800000449,800000451,800000452,800000453,800000454}
function s.trans(c,code,e,tp)
 return c:IsType(TYPE_FUSION) and c.aurelius_base and c.aurelius_base==code and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.base(c,e,tp)
 if not c:IsFaceup() or not c:IsSetCard(0x9008) or not c:IsAbleToRemoveAsCost() then return false end
 if Duel.GetMZoneCount(tp,c)<=0 and Duel.GetLocationCountFromEx(tp,tp,c)<=0 then return false end
 return Duel.IsExistingMatchingCard(function(fc) return fc.aurelius_base and c:IsCode(fc.aurelius_base) and s.trans(fc,fc.aurelius_base,e,tp) end,tp,LOCATION_EXTRA,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.base,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=Duel.SelectMatchingCard(tp,s.base,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
 local choices=Duel.GetMatchingGroup(function(fc) return fc.aurelius_base and tc:IsCode(fc.aurelius_base) and s.trans(fc,fc.aurelius_base,e,tp) end,tp,LOCATION_EXTRA,0,nil)
 local fc=choices:GetFirst()
 if choices:FilterCount(function(f) return f.aurelius_base~=fc.aurelius_base end,nil)>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  fc=choices:Select(tp,1,1,nil):GetFirst()
 end
 e:SetLabel(fc.aurelius_base)
 Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.op(e,tp)
 if Duel.GetLocationCountFromEx(tp,tp,nil)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.trans,tp,LOCATION_EXTRA,0,1,1,nil,e:GetLabel(),e,tp):GetFirst()
 if tc and Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
