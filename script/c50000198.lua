--Yoyo Dino Brave Red
local s,id=GetID()
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e=Fusion.CreateSummonEff({handler=c,fusfilter=aux.FilterBoolFunction(Card.IsSetCard,0x70a),matfilter=Fusion.OnFieldMat,extrafil=s.fextra,stage2=s.stage2})
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetCode(0)
 e:SetRange(LOCATION_PZONE)
 e:SetCountLimit(1,id)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_EXTRA)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(function(e) return e:GetHandler():IsFaceup() end)
 e2:SetCost(s.thcost)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
s.listed_names={50000191}
function s.check(tp,sg,fc)
 return sg:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)<=1
end
function s.fextra(e,tp,mg)
 if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,50000191),tp,LOCATION_MZONE,0,1,nil) then
  return Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,LOCATION_EXTRA,0,nil),s.check
 end
end
function s.desfilter(c)
 return c:IsFaceup() and c:IsSetCard(0x70a)
end
function s.stage2(e,tc,tp,mg,chk)
 if chk==1 and tc and tc:IsLocation(LOCATION_MZONE) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
  if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 end
end
function s.costfilter(c)
 return c:IsFaceup() and c:IsCode(50000191)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckReleaseGroupCost(tp,s.costfilter,1,false,nil,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
 local g=Duel.SelectReleaseGroupCost(tp,s.costfilter,1,1,false,nil,nil)
 Duel.Release(g,REASON_COST)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToHand() end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT) end
end
