local s,id=GetID()
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_PZONE)
 e:SetCountLimit(1,id)
 e:SetCost(s.pcost)
 e:SetTarget(s.ptg)
 e:SetOperation(s.pop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={SET_FLUFFAL,SET_EDGE_IMP,SET_FRIGHTFUR}
function s.pcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,500) end
 Duel.PayLPCost(tp,500)
end
function s.search(c)
 return c:IsMonster() and c:IsSetCard({SET_FLUFFAL,SET_EDGE_IMP}) and c:IsAbleToHand()
end
function s.ptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.limit(e,c) return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION) end
function s.pop(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetTargetRange(1,0)
 e1:SetTarget(s.limit)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.fus(c) return c:IsFaceup() and c:IsSetCard(SET_FRIGHTFUR) and c:IsType(TYPE_FUSION) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.fus(chkc) or chkc:IsControler(1-tp) and chkc:IsOnField() end
 if chk==0 then return Duel.IsExistingTarget(s.fus,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,s.fus,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 e:SetLabelObject(g:GetFirst())
 g:Merge(Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil))
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
function s.mat(c,e,tp,fc)
 return fc:ListsCodeAsMaterial(c:GetCode()) and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0) and (c:IsLocation(LOCATION_EXTRA) or Duel.GetLocationCount(tp,LOCATION_MZONE)>0) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.op(e,tp)
 local g=Duel.GetTargetCards(e)
 local fc=e:GetLabelObject()
 if Duel.Destroy(g,REASON_EFFECT)==0 or not Duel.GetOperatedGroup():IsContains(fc) then return end
 local mg=Duel.GetMatchingGroup(s.mat,tp,LOCATION_DECK|LOCATION_EXTRA|LOCATION_GRAVE,0,nil,e,tp,fc)
 if #mg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
 Duel.BreakEffect()
 local summoned=Group.CreateGroup()
 while #mg>0 and Duel.IsPlayerCanSpecialSummonCount(tp,#summoned+1) do
  local pg=mg:Filter(s.mat,nil,e,tp,fc)
  if #pg==0 then break end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local tc=pg:Select(tp,1,1,nil):GetFirst()
  mg:RemoveCard(tc)
  if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
   summoned:AddCard(tc)
   for _,code in ipairs({EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM,EFFECT_CANNOT_BE_SYNCHRO_MATERIAL,EFFECT_CANNOT_BE_XYZ_MATERIAL,EFFECT_CANNOT_BE_LINK_MATERIAL}) do
    local ex=Effect.CreateEffect(e:GetHandler())
    ex:SetType(EFFECT_TYPE_SINGLE)
    ex:SetCode(code)
    ex:SetValue(1)
    ex:SetReset(RESET_EVENT|RESETS_STANDARD)
    tc:RegisterEffect(ex)
   end
  end
 end
 if #summoned>0 then Duel.SpecialSummonComplete() end
end
